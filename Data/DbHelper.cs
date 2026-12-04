using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;

namespace gram_sahayak.Data
{
    public static class DbHelper
    {
        private static readonly string FallbackConnectionString = 
            "Server=(localdb)\\MSSQLLocalDB;Database=GramSahayakDB;Integrated Security=True;";

        public static string GetConnectionString()
        {
            var config = ConfigurationManager.ConnectionStrings["GramSahayakDB"];
            if (config != null && !string.IsNullOrWhiteSpace(config.ConnectionString))
            {
                return config.ConnectionString;
            }
            return FallbackConnectionString;
        }

        public static SqlConnection GetConnection()
        {
            var con = new SqlConnection(GetConnectionString());
            return con;
        }

        public static void EnsureDatabaseAndTables()
        {
            try
            {
                // Ensure target database exists on a fresh SQL Server / LocalDB instance
                var builder = new SqlConnectionStringBuilder(GetConnectionString());
                string dbName = builder.InitialCatalog;
                if (!string.IsNullOrWhiteSpace(dbName))
                {
                    builder.InitialCatalog = "master";
                    using (var masterCon = new SqlConnection(builder.ConnectionString))
                    {
                        masterCon.Open();
                        string createDbSql = @"
                            IF DB_ID(@DbName) IS NULL
                            BEGIN
                                DECLARE @sql NVARCHAR(MAX) = N'CREATE DATABASE ' + QUOTENAME(@DbName);
                                EXEC sp_executesql @sql;
                            END";
                        using (var createCmd = new SqlCommand(createDbSql, masterCon))
                        {
                            createCmd.Parameters.AddWithValue("@DbName", dbName);
                            createCmd.ExecuteNonQuery();
                        }
                    }
                }

                using (var con = GetConnection())
                {
                    con.Open();

                    string ddl = @"
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
                    BEGIN
                        CREATE TABLE Users (
                            UserId INT IDENTITY(1,1) PRIMARY KEY,
                            FullName NVARCHAR(150) NOT NULL,
                            Email NVARCHAR(150) NOT NULL UNIQUE,
                            Mobile NVARCHAR(15) NOT NULL,
                            AadhaarNumber NVARCHAR(20) NULL,
                            PasswordSalt NVARCHAR(256) NOT NULL,
                            PasswordHash NVARCHAR(256) NOT NULL,
                            Gender NVARCHAR(20) NULL,
                            DateOfBirth NVARCHAR(30) NULL,
                            Address NVARCHAR(300) NULL,
                            District NVARCHAR(100) NULL,
                            Taluka NVARCHAR(100) NULL,
                            Pincode NVARCHAR(10) NULL,
                            Occupation NVARCHAR(100) NULL,
                            Category NVARCHAR(50) NULL,
                            CreatedAt DATETIME DEFAULT GETDATE(),
                            UpdatedAt DATETIME DEFAULT GETDATE()
                        );
                    END;

                    -- Add AadhaarNumber if missing
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'AadhaarNumber')
                    BEGIN
                        ALTER TABLE Users ADD AadhaarNumber NVARCHAR(20) NULL;
                    END;

                    -- Add Personal Info columns if missing
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Gender')
                    BEGIN
                        ALTER TABLE Users ADD Gender NVARCHAR(20) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'DateOfBirth')
                    BEGIN
                        ALTER TABLE Users ADD DateOfBirth NVARCHAR(30) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Address')
                    BEGIN
                        ALTER TABLE Users ADD Address NVARCHAR(300) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'District')
                    BEGIN
                        ALTER TABLE Users ADD District NVARCHAR(100) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Taluka')
                    BEGIN
                        ALTER TABLE Users ADD Taluka NVARCHAR(100) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Pincode')
                    BEGIN
                        ALTER TABLE Users ADD Pincode NVARCHAR(10) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Occupation')
                    BEGIN
                        ALTER TABLE Users ADD Occupation NVARCHAR(100) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Category')
                    BEGIN
                        ALTER TABLE Users ADD Category NVARCHAR(50) NULL;
                    END;

                    -- Ensure unique constraint on Mobile
                    IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UQ_Users_Mobile' AND object_id = OBJECT_ID('Users'))
                    BEGIN
                        IF NOT EXISTS (SELECT Mobile FROM Users GROUP BY Mobile HAVING COUNT(*) > 1)
                        BEGIN
                            ALTER TABLE Users ADD CONSTRAINT UQ_Users_Mobile UNIQUE (Mobile);
                        END;
                    END;

                    -- Ensure unique filtered index on AadhaarNumber (allows multiple NULLs/empty, but unique for any entered 12-digit Aadhaar)
                    IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UQ_Users_Aadhaar' AND object_id = OBJECT_ID('Users'))
                    BEGIN
                        IF NOT EXISTS (SELECT AadhaarNumber FROM Users WHERE AadhaarNumber IS NOT NULL AND AadhaarNumber <> '' GROUP BY AadhaarNumber HAVING COUNT(*) > 1)
                        BEGIN
                            CREATE UNIQUE NONCLUSTERED INDEX UQ_Users_Aadhaar 
                            ON Users(AadhaarNumber) 
                            WHERE AadhaarNumber IS NOT NULL AND AadhaarNumber <> '';
                        END;
                    END;

                    -- Schemes Table
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Schemes')
                    BEGIN
                        CREATE TABLE Schemes (
                            SchemeId INT IDENTITY(1,1) PRIMARY KEY,
                            SchemeName NVARCHAR(200) NOT NULL,
                            GujaratiName NVARCHAR(200) NULL,
                            Category NVARCHAR(100) NOT NULL,
                            Benefit NVARCHAR(300) NOT NULL,
                            EligibilityCriteria NVARCHAR(500) NULL,
                            Department NVARCHAR(150) NULL,
                            ApplicationLink NVARCHAR(300) NULL,
                            CreatedAt DATETIME DEFAULT GETDATE()
                        );

                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink)
                        VALUES 
                        (N'PM Kisan Samman Nidhi', N'પીએમ કિસાન સન્માન નિધિ', N'Agriculture', N'Rs. 6,000 per year in 3 DBT installments', N'Landholding farmer families with valid 7/12 & Aadhaar', N'Ministry of Agriculture', N'https://pmkisan.gov.in'),
                        (N'Ayushman Bharat PM-JAY', N'આયુષ્માન ભારત યોજના', N'Healthcare', N'Cashless medical cover up to Rs. 5 Lakh per family per year', N'SECC identified & low-income families', N'Ministry of Health', N'https://pmjay.gov.in'),
                        (N'PM Awas Yojana (Gramin)', N'પ્રધાનમંત્રી આવાસ યોજના', N'Housing', N'Assistance up to Rs. 1,20,000 for constructing pucca house', N'Homeless and kutcha-house rural households', N'Ministry of Rural Development', N'https://pmayg.nic.in'),
                        (N'Mukhyamantri Amrutam (MA) Yojana', N'મુખ્યમંત્રી અમૃતમ (મા) યોજના', N'Healthcare', N'Cashless treatment up to Rs. 5 Lakh in Gujarat empaneled hospitals', N'Gujarat families with income below 4 Lakh', N'Govt of Gujarat', N'https://magujarat.com'),
                        (N'Kisan Credit Card (KCC)', N'કિસાન ક્રેડિટ કાર્ડ', N'Agriculture', N'Short term farm credit up to Rs. 3 Lakh at low interest', N'All farmers, sharecroppers, and dairy farmers', N'Ministry of Agriculture', N'https://pmkisan.gov.in');
                    END;

                    -- Repair any previously seeded Schemes rows affected by ANSI/UTF-8 mojibake or missing Unicode prefix
                    UPDATE Schemes SET GujaratiName = N'પીએમ કિસાન સન્માન નિધિ'
                    WHERE SchemeName = N'PM Kisan Samman Nidhi' AND (GujaratiName LIKE N'%à%' OR GujaratiName LIKE N'%?%' OR GujaratiName IS NULL);

                    UPDATE Schemes SET GujaratiName = N'આયુષ્માન ભારત યોજના'
                    WHERE SchemeName = N'Ayushman Bharat PM-JAY' AND (GujaratiName LIKE N'%à%' OR GujaratiName LIKE N'%?%' OR GujaratiName IS NULL);

                    UPDATE Schemes SET GujaratiName = N'પ્રધાનમંત્રી આવાસ યોજના'
                    WHERE SchemeName = N'PM Awas Yojana (Gramin)' AND (GujaratiName LIKE N'%à%' OR GujaratiName LIKE N'%?%' OR GujaratiName IS NULL);

                    UPDATE Schemes SET GujaratiName = N'સુકન્યા સમૃદ્ધિ યોજના'
                    WHERE SchemeName = N'Sukanya Samriddhi Yojana' AND (GujaratiName LIKE N'%à%' OR GujaratiName LIKE N'%?%' OR GujaratiName IS NULL);

                    UPDATE Schemes SET GujaratiName = N'મુખ્યમંત્રી અમૃતમ (મા) યોજના'
                    WHERE SchemeName = N'Mukhyamantri Amrutam (MA) Yojana' AND (GujaratiName LIKE N'%à%' OR GujaratiName LIKE N'%?%' OR GujaratiName IS NULL);

                    UPDATE Schemes SET GujaratiName = N'કિસાન ક્રેડિટ કાર્ડ'
                    WHERE SchemeName = N'Kisan Credit Card (KCC)' AND (GujaratiName LIKE N'%à%' OR GujaratiName LIKE N'%?%' OR GujaratiName IS NULL);

                    -- Add filtering metadata columns on Schemes if missing
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Schemes') AND name = 'ShortBenefit')
                    BEGIN
                        ALTER TABLE Schemes ADD ShortBenefit NVARCHAR(120) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Schemes') AND name = 'MaxIncomeLimit')
                    BEGIN
                        ALTER TABLE Schemes ADD MaxIncomeLimit INT NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Schemes') AND name = 'StateScope')
                    BEGIN
                        ALTER TABLE Schemes ADD StateScope NVARCHAR(50) NULL;
                    END;

                    -- Ensure full scheme catalog is present
                    IF NOT EXISTS (SELECT 1 FROM Schemes WHERE SchemeName = N'Sukanya Samriddhi Yojana')
                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
                        VALUES (N'Sukanya Samriddhi Yojana', N'સુકન્યા સમૃદ્ધિ યોજના', N'Women', N'High-interest tax-free savings for girl child education and future', N'Girl child below 10 years of age', N'Ministry of Finance', N'https://www.nsiindia.gov.in/', N'Long-term savings', 300000, N'national');

                    IF NOT EXISTS (SELECT 1 FROM Schemes WHERE SchemeName = N'PM Shram Yogi Maandhan')
                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
                        VALUES (N'PM Shram Yogi Maandhan', N'પ્રધાનમંત્રી શ્રમ યોગી માનધન', N'Pension', N'Voluntary contributory monthly pension of Rs. 3,000 after age 60', N'Unorganised workers aged 18-40 with monthly income up to Rs. 15,000', N'Ministry of Labour', N'https://maandhan.in/', N'Monthly pension', 250000, N'national');

                    IF NOT EXISTS (SELECT 1 FROM Schemes WHERE SchemeName = N'Post Matric Scholarship')
                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
                        VALUES (N'Post Matric Scholarship', N'પોસ્ટ મેટ્રિક શિષ્યવૃત્તિ', N'Education', N'Tuition fee and maintenance scholarship assistance for eligible students', N'Students studying post-matric courses meeting income & category norms', N'Social Justice & Education Dept', N'https://scholarships.gov.in/', N'Education assistance', 250000, N'gujarat');

                    IF NOT EXISTS (SELECT 1 FROM Schemes WHERE SchemeName = N'National Social Assistance Programme')
                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
                        VALUES (N'National Social Assistance Programme', N'રાષ્ટ્રીય સામાજિક સહાય કાર્યક્રમ', N'Senior', N'Social pension support for senior citizens, widows, and persons with disability', N'BPL elderly citizens aged 60+ and eligible vulnerable households', N'Ministry of Rural Development', N'https://nsap.nic.in/', N'Pension support', 250000, N'national');

                    IF NOT EXISTS (SELECT 1 FROM Schemes WHERE SchemeName = N'Pradhan Mantri Fasal Bima Yojana')
                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
                        VALUES (N'Pradhan Mantri Fasal Bima Yojana', N'પ્રધાનમંત્રી ફસલ વીમા યોજના', N'Agriculture', N'Comprehensive crop insurance against natural calamities and crop loss', N'Loanee and non-loanee farmers cultivating notified crops', N'Ministry of Agriculture', N'https://pmfby.gov.in/', N'Crop insurance', 500000, N'national');

                    IF NOT EXISTS (SELECT 1 FROM Schemes WHERE SchemeName = N'Pradhan Mantri Ujjwala Yojana')
                        INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
                        VALUES (N'Pradhan Mantri Ujjwala Yojana', N'પ્રધાનમંત્રી ઉજ્જવલા યોજના', N'Women', N'Clean cooking LPG connection support for women from low-income households', N'Adult women from BPL / SECC / priority ration card households', N'Ministry of Petroleum & Natural Gas', N'https://www.pmuy.gov.in/', N'LPG connection support', 300000, N'national');

                    -- Backfill ShortBenefit, MaxIncomeLimit, StateScope for initially seeded schemes
                    UPDATE Schemes SET ShortBenefit = N'₹6,000 / year', MaxIncomeLimit = 250000, StateScope = N'national'
                    WHERE SchemeName = N'PM Kisan Samman Nidhi' AND (ShortBenefit IS NULL OR MaxIncomeLimit IS NULL OR StateScope IS NULL);

                    UPDATE Schemes SET ShortBenefit = N'Up to ₹5 lakh', MaxIncomeLimit = 250000, StateScope = N'national'
                    WHERE SchemeName = N'Ayushman Bharat PM-JAY' AND (ShortBenefit IS NULL OR MaxIncomeLimit IS NULL OR StateScope IS NULL);

                    UPDATE Schemes SET ShortBenefit = N'Housing assistance', MaxIncomeLimit = 300000, StateScope = N'national'
                    WHERE SchemeName = N'PM Awas Yojana (Gramin)' AND (ShortBenefit IS NULL OR MaxIncomeLimit IS NULL OR StateScope IS NULL);

                    UPDATE Schemes SET ShortBenefit = N'Up to ₹5 lakh', MaxIncomeLimit = 400000, StateScope = N'gujarat'
                    WHERE SchemeName = N'Mukhyamantri Amrutam (MA) Yojana' AND (ShortBenefit IS NULL OR MaxIncomeLimit IS NULL OR StateScope IS NULL);

                    UPDATE Schemes SET ShortBenefit = N'Up to ₹3 lakh credit', MaxIncomeLimit = 500000, StateScope = N'national'
                    WHERE SchemeName = N'Kisan Credit Card (KCC)' AND (ShortBenefit IS NULL OR MaxIncomeLimit IS NULL OR StateScope IS NULL);

                    UPDATE Schemes SET ShortBenefit = N'Long-term savings', MaxIncomeLimit = 300000, StateScope = N'national'
                    WHERE SchemeName = N'Sukanya Samriddhi Yojana' AND (ShortBenefit IS NULL OR MaxIncomeLimit IS NULL OR StateScope IS NULL);

                    -- Eligibility Applications Table (FK referencing Users)
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'EligibilityApplications')
                    BEGIN
                        CREATE TABLE EligibilityApplications (
                            ApplicationId INT IDENTITY(1,1) PRIMARY KEY,
                            UserId INT NULL,
                            ApplicantName NVARCHAR(150) NULL,
                            Gender NVARCHAR(20) NULL,
                            Age INT NULL,
                            IncomeCategory NVARCHAR(50) NULL,
                            CasteCategory NVARCHAR(50) NULL,
                            LandHolding NVARCHAR(50) NULL,
                            Occupation NVARCHAR(100) NULL,
                            StateName NVARCHAR(100) NULL,
                            HouseType NVARCHAR(50) NULL,
                            FamilySize INT NULL,
                            EligibleSchemes NVARCHAR(MAX) NULL,
                            ApplicationStatus NVARCHAR(50) DEFAULT 'Verified',
                            SubmittedAt DATETIME DEFAULT GETDATE()
                        );
                    END;

                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('EligibilityApplications') AND name = 'Occupation')
                    BEGIN
                        ALTER TABLE EligibilityApplications ADD Occupation NVARCHAR(100) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('EligibilityApplications') AND name = 'StateName')
                    BEGIN
                        ALTER TABLE EligibilityApplications ADD StateName NVARCHAR(100) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('EligibilityApplications') AND name = 'HouseType')
                    BEGIN
                        ALTER TABLE EligibilityApplications ADD HouseType NVARCHAR(50) NULL;
                    END;
                    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('EligibilityApplications') AND name = 'FamilySize')
                    BEGIN
                        ALTER TABLE EligibilityApplications ADD FamilySize INT NULL;
                    END;

                    -- Foreign Key: EligibilityApplications -> Users
                    IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_App_User')
                    BEGIN
                        ALTER TABLE EligibilityApplications ADD CONSTRAINT FK_App_User 
                        FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL;
                    END;

                    -- Contact & Support Inquiries Table (FK referencing Users)
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ContactInquiries')
                    BEGIN
                        CREATE TABLE ContactInquiries (
                            InquiryId INT IDENTITY(1,1) PRIMARY KEY,
                            UserId INT NULL,
                            Name NVARCHAR(100) NULL,
                            Email NVARCHAR(150) NULL,
                            Subject NVARCHAR(200) NULL,
                            Message NVARCHAR(MAX) NULL,
                            Status NVARCHAR(50) DEFAULT 'Pending',
                            SubmittedAt DATETIME DEFAULT GETDATE()
                        );
                    END;

                    -- Foreign Key: ContactInquiries -> Users
                    IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Inquiry_User')
                    BEGIN
                        ALTER TABLE ContactInquiries ADD CONSTRAINT FK_Inquiry_User 
                        FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL;
                    END;

                    -- Saved Schemes Table (Real Junction Table linking Users and Schemes via Foreign Keys)
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'SavedSchemes')
                    BEGIN
                        CREATE TABLE SavedSchemes (
                            SavedId INT IDENTITY(1,1) PRIMARY KEY,
                            UserId INT NOT NULL,
                            SchemeId INT NOT NULL,
                            SavedAt DATETIME DEFAULT GETDATE()
                        );
                    END;

                    -- Foreign Key: SavedSchemes -> Users
                    IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Saved_User')
                    BEGIN
                        ALTER TABLE SavedSchemes ADD CONSTRAINT FK_Saved_User 
                        FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE;
                    END;

                    -- Foreign Key: SavedSchemes -> Schemes
                    IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Saved_Scheme')
                    BEGIN
                        ALTER TABLE SavedSchemes ADD CONSTRAINT FK_Saved_Scheme 
                        FOREIGN KEY (SchemeId) REFERENCES Schemes(SchemeId) ON DELETE CASCADE;
                    END;

                    -- Unique constraint so a user cannot bookmark the same scheme twice
                    IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UQ_Saved_User_Scheme' AND object_id = OBJECT_ID('SavedSchemes'))
                    BEGIN
                        ALTER TABLE SavedSchemes ADD CONSTRAINT UQ_Saved_User_Scheme UNIQUE (UserId, SchemeId);
                    END;

                    -- Citizen Feedback Table (Star Ratings & Comments)
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'CitizenFeedback')
                    BEGIN
                        CREATE TABLE CitizenFeedback (
                            FeedbackId INT IDENTITY(1,1) PRIMARY KEY,
                            UserId INT NULL,
                            Rating INT NOT NULL,
                            Comments NVARCHAR(MAX) NOT NULL,
                            SubmittedAt DATETIME DEFAULT GETDATE()
                        );
                    END;

                    -- Foreign Key: CitizenFeedback -> Users
                    IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Feedback_User')
                    BEGIN
                        ALTER TABLE CitizenFeedback ADD CONSTRAINT FK_Feedback_User 
                        FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL;
                    END;

                    -- Password Reset OTPs Table (FK referencing Users)
                    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'PasswordResetOtps')
                    BEGIN
                        CREATE TABLE PasswordResetOtps (
                            OtpId INT IDENTITY(1,1) PRIMARY KEY,
                            UserId INT NOT NULL,
                            Email NVARCHAR(150) NOT NULL,
                            OtpSalt NVARCHAR(128) NOT NULL,
                            OtpHash NVARCHAR(256) NOT NULL,
                            ExpiresAt DATETIME NOT NULL,
                            AttemptCount INT NOT NULL DEFAULT 0,
                            IsUsed BIT NOT NULL DEFAULT 0,
                            CreatedAt DATETIME DEFAULT GETDATE()
                        );
                    END;

                    -- Foreign Key: PasswordResetOtps -> Users
                    IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_PasswordResetOtps_User')
                    BEGIN
                        ALTER TABLE PasswordResetOtps ADD CONSTRAINT FK_PasswordResetOtps_User
                        FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE;
                    END;
                    ";

                    using (var cmd = new SqlCommand(ddl, con))
                    {
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch
            {
                // Soft fail if DB is temporarily offline or in migration
            }
        }

        public static void HashPassword(string password, out string salt, out string hash)
        {
            using (var generator = RandomNumberGenerator.Create())
            {
                byte[] saltBytes = new byte[16];
                generator.GetBytes(saltBytes);
                salt = Convert.ToBase64String(saltBytes);

                using (var deriveBytes = new Rfc2898DeriveBytes(password, saltBytes, 100000))
                {
                    byte[] hashBytes = deriveBytes.GetBytes(32);
                    hash = Convert.ToBase64String(hashBytes);
                }
            }
        }

        public static bool VerifyPassword(string password, string salt, string hash)
        {
            try
            {
                byte[] saltBytes = Convert.FromBase64String(salt);
                using (var deriveBytes = new Rfc2898DeriveBytes(password, saltBytes, 100000))
                {
                    byte[] hashBytes = deriveBytes.GetBytes(32);
                    string computedHash = Convert.ToBase64String(hashBytes);
                    return computedHash == hash;
                }
            }
            catch
            {
                return false;
            }
        }

        public static bool ValidateUser(string identifier, string password, out UserProfile user)
        {
            user = null;
            if (string.IsNullOrWhiteSpace(identifier) || string.IsNullOrWhiteSpace(password))
            {
                return false;
            }

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"SELECT TOP 1 * FROM Users 
                                   WHERE Email = @Id OR Mobile = @Id OR AadhaarNumber = @Id";
                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@Id", identifier.Trim());
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string salt = reader["PasswordSalt"]?.ToString() ?? "";
                                string hash = reader["PasswordHash"]?.ToString() ?? "";

                                if (VerifyPassword(password, salt, hash))
                                {
                                    user = MapUserFromReader(reader);
                                    return true;
                                }
                            }
                        }
                    }
                }
            }
            catch
            {
                // DB error
            }

            return false;
        }

        public static UserProfile GetUserById(int userId)
        {
            try
            {
                using (var con = GetConnection())
                {
                    string sql = "SELECT TOP 1 * FROM Users WHERE UserId = @UserId";
                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return MapUserFromReader(reader);
                            }
                        }
                    }
                }
            }
            catch
            {
            }
            return null;
        }

        public static UserProfile GetUserByEmail(string email)
        {
            if (string.IsNullOrWhiteSpace(email))
            {
                return null;
            }

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"SELECT TOP 1 * FROM Users WHERE LOWER(Email) = LOWER(@Email)";
                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@Email", email.Trim());
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return MapUserFromReader(reader);
                            }
                        }
                    }
                }
            }
            catch
            {
            }
            return null;
        }

        private static string ComputeOtpHash(string otpCode, string saltBase64)
        {
            byte[] saltBytes = Convert.FromBase64String(saltBase64);
            byte[] otpBytes = System.Text.Encoding.UTF8.GetBytes(otpCode ?? string.Empty);
            byte[] combined = new byte[saltBytes.Length + otpBytes.Length];
            Buffer.BlockCopy(saltBytes, 0, combined, 0, saltBytes.Length);
            Buffer.BlockCopy(otpBytes, 0, combined, saltBytes.Length, otpBytes.Length);

            using (var sha = SHA256.Create())
            {
                return Convert.ToBase64String(sha.ComputeHash(combined));
            }
        }

        private static bool FixedTimeEquals(string a, string b)
        {
            if (a == null || b == null || a.Length != b.Length)
            {
                return false;
            }
            int diff = 0;
            for (int i = 0; i < a.Length; i++)
            {
                diff |= a[i] ^ b[i];
            }
            return diff == 0;
        }

        private static string GenerateSixDigitOtp()
        {
            byte[] bytes = new byte[4];
            using (var rng = RandomNumberGenerator.Create())
            {
                while (true)
                {
                    rng.GetBytes(bytes);
                    uint value = BitConverter.ToUInt32(bytes, 0);
                    // Reject values that would cause modulo bias over 900,000 buckets
                    uint limit = (uint.MaxValue / 900000u) * 900000u;
                    if (value < limit)
                    {
                        uint code = 100000u + (value % 900000u);
                        return code.ToString("D6");
                    }
                }
            }
        }

        public static bool CreatePasswordResetOtp(int userId, string email, out string otpCode, out string errorMessage)
        {
            otpCode = string.Empty;
            errorMessage = string.Empty;

            if (userId <= 0 || string.IsNullOrWhiteSpace(email))
            {
                errorMessage = "A registered email address is required.";
                return false;
            }

            try
            {
                otpCode = GenerateSixDigitOtp();
                byte[] saltBytes = new byte[16];
                using (var rng = RandomNumberGenerator.Create())
                {
                    rng.GetBytes(saltBytes);
                }
                string salt = Convert.ToBase64String(saltBytes);
                string hash = ComputeOtpHash(otpCode, salt);

                using (var con = GetConnection())
                {
                    con.Open();

                    string invalidateSql = @"UPDATE PasswordResetOtps SET IsUsed = 1 WHERE UserId = @UserId AND IsUsed = 0";
                    using (var invalidateCmd = new SqlCommand(invalidateSql, con))
                    {
                        invalidateCmd.Parameters.AddWithValue("@UserId", userId);
                        invalidateCmd.ExecuteNonQuery();
                    }

                    string insertSql = @"
                        INSERT INTO PasswordResetOtps (UserId, Email, OtpSalt, OtpHash, ExpiresAt, AttemptCount, IsUsed, CreatedAt)
                        VALUES (@UserId, @Email, @OtpSalt, @OtpHash, DATEADD(MINUTE, 10, GETDATE()), 0, 0, GETDATE())";

                    using (var insertCmd = new SqlCommand(insertSql, con))
                    {
                        insertCmd.Parameters.AddWithValue("@UserId", userId);
                        insertCmd.Parameters.AddWithValue("@Email", email.Trim().ToLowerInvariant());
                        insertCmd.Parameters.AddWithValue("@OtpSalt", salt);
                        insertCmd.Parameters.AddWithValue("@OtpHash", hash);
                        insertCmd.ExecuteNonQuery();
                    }
                }

                return true;
            }
            catch (Exception ex)
            {
                otpCode = string.Empty;
                errorMessage = "Unable to generate OTP: " + ex.Message;
                return false;
            }
        }

        public static bool VerifyPasswordResetOtp(string email, string otpCode, out int userId, out string errorMessage)
        {
            userId = 0;
            errorMessage = string.Empty;

            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(otpCode))
            {
                errorMessage = "Email address and 6-digit OTP are required.";
                return false;
            }

            try
            {
                using (var con = GetConnection())
                {
                    con.Open();

                    string selectSql = @"
                        SELECT TOP 1 OtpId, UserId, OtpSalt, OtpHash, ExpiresAt, AttemptCount
                        FROM PasswordResetOtps
                        WHERE LOWER(Email) = LOWER(@Email) AND IsUsed = 0
                        ORDER BY CreatedAt DESC, OtpId DESC";

                    int otpId = 0;
                    string salt = string.Empty;
                    string storedHash = string.Empty;
                    DateTime expiresAt = DateTime.MinValue;
                    int attemptCount = 0;

                    using (var cmd = new SqlCommand(selectSql, con))
                    {
                        cmd.Parameters.AddWithValue("@Email", email.Trim());
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                errorMessage = "No active OTP was found for this email. Please request a new OTP.";
                                return false;
                            }

                            otpId = Convert.ToInt32(reader["OtpId"]);
                            userId = Convert.ToInt32(reader["UserId"]);
                            salt = reader["OtpSalt"]?.ToString() ?? "";
                            storedHash = reader["OtpHash"]?.ToString() ?? "";
                            expiresAt = Convert.ToDateTime(reader["ExpiresAt"]);
                            attemptCount = Convert.ToInt32(reader["AttemptCount"]);
                        }
                    }

                    if (DateTime.Now > expiresAt)
                    {
                        using (var expireCmd = new SqlCommand("UPDATE PasswordResetOtps SET IsUsed = 1 WHERE OtpId = @OtpId", con))
                        {
                            expireCmd.Parameters.AddWithValue("@OtpId", otpId);
                            expireCmd.ExecuteNonQuery();
                        }
                        errorMessage = "This OTP has expired. Please request a new OTP.";
                        return false;
                    }

                    if (attemptCount >= 5)
                    {
                        errorMessage = "Maximum verification attempts reached. Please request a new OTP.";
                        return false;
                    }

                    string enteredHash = ComputeOtpHash(otpCode.Trim(), salt);
                    if (!FixedTimeEquals(enteredHash, storedHash))
                    {
                        using (var attemptCmd = new SqlCommand("UPDATE PasswordResetOtps SET AttemptCount = AttemptCount + 1 WHERE OtpId = @OtpId", con))
                        {
                            attemptCmd.Parameters.AddWithValue("@OtpId", otpId);
                            attemptCmd.ExecuteNonQuery();
                        }
                        int remaining = Math.Max(0, 4 - attemptCount);
                        errorMessage = remaining > 0
                            ? $"Invalid OTP. {remaining} attempt(s) remaining."
                            : "Invalid OTP. Maximum attempts reached; please request a new OTP.";
                        return false;
                    }

                    return true;
                }
            }
            catch (Exception ex)
            {
                errorMessage = "Could not verify OTP: " + ex.Message;
                return false;
            }
        }

        public static bool ResetUserPasswordWithOtp(string email, string otpCode, string newPassword, out string errorMessage)
        {
            errorMessage = string.Empty;

            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(otpCode) || string.IsNullOrWhiteSpace(newPassword))
            {
                errorMessage = "Email, OTP, and new password are required.";
                return false;
            }

            int userId;
            if (!VerifyPasswordResetOtp(email, otpCode, out userId, out errorMessage))
            {
                return false;
            }

            try
            {
                string newSalt, newHash;
                HashPassword(newPassword, out newSalt, out newHash);

                using (var con = GetConnection())
                {
                    con.Open();
                    using (var tx = con.BeginTransaction())
                    {
                        string updateUserSql = @"
                            UPDATE Users
                            SET PasswordSalt = @PasswordSalt,
                                PasswordHash = @PasswordHash,
                                UpdatedAt = GETDATE()
                            WHERE UserId = @UserId AND LOWER(Email) = LOWER(@Email)";

                        using (var userCmd = new SqlCommand(updateUserSql, con, tx))
                        {
                            userCmd.Parameters.AddWithValue("@PasswordSalt", newSalt);
                            userCmd.Parameters.AddWithValue("@PasswordHash", newHash);
                            userCmd.Parameters.AddWithValue("@UserId", userId);
                            userCmd.Parameters.AddWithValue("@Email", email.Trim());

                            int affected = userCmd.ExecuteNonQuery();
                            if (affected <= 0)
                            {
                                tx.Rollback();
                                errorMessage = "User account could not be updated.";
                                return false;
                            }
                        }

                        string consumeOtpSql = @"
                            UPDATE PasswordResetOtps
                            SET IsUsed = 1
                            WHERE UserId = @UserId AND IsUsed = 0";

                        using (var otpCmd = new SqlCommand(consumeOtpSql, con, tx))
                        {
                            otpCmd.Parameters.AddWithValue("@UserId", userId);
                            otpCmd.ExecuteNonQuery();
                        }

                        tx.Commit();
                        return true;
                    }
                }
            }
            catch (Exception ex)
            {
                errorMessage = "Failed to reset password: " + ex.Message;
                return false;
            }
        }

        public static UserProfile GetUserByIdentifier(string identifier)
        {
            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"SELECT TOP 1 * FROM Users 
                                   WHERE Email = @Id OR Mobile = @Id OR AadhaarNumber = @Id";
                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@Id", identifier.Trim());
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                return MapUserFromReader(reader);
                            }
                        }
                    }
                }
            }
            catch
            {
            }
            return null;
        }

        public static bool RegisterUser(string fullName, string email, string mobile, string password, string aadhaar, out int newUserId, out string errorMessage)
        {
            newUserId = 0;
            errorMessage = string.Empty;

            try
            {
                string salt, hash;
                HashPassword(password, out salt, out hash);

                using (var con = GetConnection())
                {
                    con.Open();

                    // Check for existing Email, Mobile, or Aadhaar
                    string checkSql = @"
                        SELECT 
                            ISNULL(SUM(CASE WHEN LOWER(Email) = LOWER(@Email) THEN 1 ELSE 0 END), 0) AS EmailCount,
                            ISNULL(SUM(CASE WHEN Mobile = @Mobile THEN 1 ELSE 0 END), 0) AS MobileCount,
                            ISNULL(SUM(CASE WHEN @Aadhaar IS NOT NULL AND @Aadhaar <> '' AND AadhaarNumber = @Aadhaar THEN 1 ELSE 0 END), 0) AS AadhaarCount
                        FROM Users";

                    using (var checkCmd = new SqlCommand(checkSql, con))
                    {
                        checkCmd.Parameters.AddWithValue("@Email", email.Trim().ToLowerInvariant());
                        checkCmd.Parameters.AddWithValue("@Mobile", mobile.Trim());
                        checkCmd.Parameters.AddWithValue("@Aadhaar", string.IsNullOrWhiteSpace(aadhaar) ? (object)DBNull.Value : aadhaar.Trim());

                        using (var reader = checkCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                int emailCount = Convert.ToInt32(reader["EmailCount"]);
                                int mobileCount = Convert.ToInt32(reader["MobileCount"]);
                                int aadhaarCount = Convert.ToInt32(reader["AadhaarCount"]);

                                if (emailCount > 0)
                                {
                                    errorMessage = "This email address is already registered. Please sign in.";
                                    return false;
                                }
                                if (mobileCount > 0)
                                {
                                    errorMessage = "This mobile number is already registered with another account. Please use a different mobile number or sign in.";
                                    return false;
                                }
                                if (aadhaarCount > 0)
                                {
                                    errorMessage = "This Aadhaar number is already registered with another account. Each citizen can register only once.";
                                    return false;
                                }
                            }
                        }
                    }

                    string insertSql = @"
                        INSERT INTO Users 
                        (FullName, Email, Mobile, AadhaarNumber, PasswordSalt, PasswordHash, CreatedAt, UpdatedAt)
                        VALUES
                        (@FullName, @Email, @Mobile, @AadhaarNumber, @PasswordSalt, @PasswordHash, GETDATE(), GETDATE());
                        SELECT SCOPE_IDENTITY();";

                    using (var cmd = new SqlCommand(insertSql, con))
                    {
                        cmd.Parameters.AddWithValue("@FullName", fullName.Trim());
                        cmd.Parameters.AddWithValue("@Email", email.Trim().ToLowerInvariant());
                        cmd.Parameters.AddWithValue("@Mobile", mobile.Trim());
                        cmd.Parameters.AddWithValue("@AadhaarNumber", string.IsNullOrWhiteSpace(aadhaar) ? (object)DBNull.Value : aadhaar.Trim());
                        cmd.Parameters.AddWithValue("@PasswordSalt", salt);
                        cmd.Parameters.AddWithValue("@PasswordHash", hash);

                        object result = cmd.ExecuteScalar();
                        if (result != null && int.TryParse(result.ToString(), out newUserId))
                        {
                            return true;
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627 || ex.Number == 2601)
                {
                    if (ex.Message.IndexOf("Mobile", StringComparison.OrdinalIgnoreCase) >= 0)
                    {
                        errorMessage = "This mobile number is already registered with another account.";
                    }
                    else if (ex.Message.IndexOf("Aadhaar", StringComparison.OrdinalIgnoreCase) >= 0)
                    {
                        errorMessage = "This Aadhaar number is already registered with another account.";
                    }
                    else
                    {
                        errorMessage = "This email address is already registered. Please sign in.";
                    }
                }
                else
                {
                    errorMessage = "Database error: " + ex.Message;
                }
                return false;
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }

            return false;
        }

        public static bool UpdateUserProfile(UserProfile profile, out string errorMessage)
        {
            errorMessage = string.Empty;
            if (profile == null || profile.UserId <= 0)
            {
                errorMessage = "Invalid user profile reference.";
                return false;
            }

            try
            {
                using (var con = GetConnection())
                {
                    con.Open();

                    // Check if email, mobile or aadhaar is already taken by another user (UserId <> @UserId)
                    string checkDuplicateSql = @"
                        SELECT 
                            ISNULL(SUM(CASE WHEN LOWER(Email) = LOWER(@Email) THEN 1 ELSE 0 END), 0) AS EmailCount,
                            ISNULL(SUM(CASE WHEN Mobile = @Mobile THEN 1 ELSE 0 END), 0) AS MobileCount,
                            ISNULL(SUM(CASE WHEN @Aadhaar IS NOT NULL AND @Aadhaar <> '' AND AadhaarNumber = @Aadhaar THEN 1 ELSE 0 END), 0) AS AadhaarCount
                        FROM Users 
                        WHERE UserId <> @UserId";

                    using (var checkCmd = new SqlCommand(checkDuplicateSql, con))
                    {
                        checkCmd.Parameters.AddWithValue("@Email", (profile.Email ?? string.Empty).Trim().ToLowerInvariant());
                        checkCmd.Parameters.AddWithValue("@Mobile", (profile.Mobile ?? string.Empty).Trim());
                        checkCmd.Parameters.AddWithValue("@Aadhaar", string.IsNullOrWhiteSpace(profile.AadhaarNumber) ? (object)DBNull.Value : profile.AadhaarNumber.Trim());
                        checkCmd.Parameters.AddWithValue("@UserId", profile.UserId);

                        using (var reader = checkCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                int emailCount = Convert.ToInt32(reader["EmailCount"]);
                                int mobileCount = Convert.ToInt32(reader["MobileCount"]);
                                int aadhaarCount = Convert.ToInt32(reader["AadhaarCount"]);

                                if (emailCount > 0)
                                {
                                    errorMessage = "This email address is already in use by another account.";
                                    return false;
                                }
                                if (mobileCount > 0)
                                {
                                    errorMessage = "This mobile number is already in use by another account.";
                                    return false;
                                }
                                if (aadhaarCount > 0)
                                {
                                    errorMessage = "This Aadhaar number is already linked to another account.";
                                    return false;
                                }
                            }
                        }
                    }

                    string updateSql = @"
                        UPDATE Users
                        SET FullName = @FullName,
                            Email = @Email,
                            Mobile = @Mobile,
                            AadhaarNumber = @AadhaarNumber,
                            Gender = @Gender,
                            DateOfBirth = @DateOfBirth,
                            Address = @Address,
                            District = @District,
                            Taluka = @Taluka,
                            Pincode = @Pincode,
                            Occupation = @Occupation,
                            Category = @Category,
                            UpdatedAt = GETDATE()
                        WHERE UserId = @UserId";

                    using (var cmd = new SqlCommand(updateSql, con))
                    {
                        cmd.Parameters.AddWithValue("@FullName", profile.FullName ?? string.Empty);
                        cmd.Parameters.AddWithValue("@Email", (profile.Email ?? string.Empty).ToLowerInvariant());
                        cmd.Parameters.AddWithValue("@Mobile", profile.Mobile ?? string.Empty);
                        cmd.Parameters.AddWithValue("@AadhaarNumber", string.IsNullOrWhiteSpace(profile.AadhaarNumber) ? (object)DBNull.Value : profile.AadhaarNumber.Trim());
                        cmd.Parameters.AddWithValue("@Gender", string.IsNullOrWhiteSpace(profile.Gender) ? (object)DBNull.Value : profile.Gender.Trim());
                        cmd.Parameters.AddWithValue("@DateOfBirth", string.IsNullOrWhiteSpace(profile.DateOfBirth) ? (object)DBNull.Value : profile.DateOfBirth.Trim());
                        cmd.Parameters.AddWithValue("@Address", string.IsNullOrWhiteSpace(profile.Address) ? (object)DBNull.Value : profile.Address.Trim());
                        cmd.Parameters.AddWithValue("@District", string.IsNullOrWhiteSpace(profile.District) ? (object)DBNull.Value : profile.District.Trim());
                        cmd.Parameters.AddWithValue("@Taluka", string.IsNullOrWhiteSpace(profile.Taluka) ? (object)DBNull.Value : profile.Taluka.Trim());
                        cmd.Parameters.AddWithValue("@Pincode", string.IsNullOrWhiteSpace(profile.Pincode) ? (object)DBNull.Value : profile.Pincode.Trim());
                        cmd.Parameters.AddWithValue("@Occupation", string.IsNullOrWhiteSpace(profile.Occupation) ? (object)DBNull.Value : profile.Occupation.Trim());
                        cmd.Parameters.AddWithValue("@Category", string.IsNullOrWhiteSpace(profile.Category) ? (object)DBNull.Value : profile.Category.Trim());
                        cmd.Parameters.AddWithValue("@UserId", profile.UserId);

                        int rows = cmd.ExecuteNonQuery();
                        return rows > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }
        }

        private static UserProfile MapUserFromReader(SqlDataReader reader)
        {
            return new UserProfile
            {
                UserId = Convert.ToInt32(reader["UserId"]),
                FullName = reader["FullName"]?.ToString() ?? "",
                Email = reader["Email"]?.ToString() ?? "",
                Mobile = reader["Mobile"]?.ToString() ?? "",
                AadhaarNumber = reader["AadhaarNumber"] != DBNull.Value ? reader["AadhaarNumber"].ToString() : "",
                Gender = reader["Gender"] != DBNull.Value ? reader["Gender"].ToString() : "",
                DateOfBirth = reader["DateOfBirth"] != DBNull.Value ? reader["DateOfBirth"].ToString() : "",
                Address = reader["Address"] != DBNull.Value ? reader["Address"].ToString() : "",
                District = reader["District"] != DBNull.Value ? reader["District"].ToString() : "",
                Taluka = reader["Taluka"] != DBNull.Value ? reader["Taluka"].ToString() : "",
                Pincode = reader["Pincode"] != DBNull.Value ? reader["Pincode"].ToString() : "",
                Occupation = reader["Occupation"] != DBNull.Value ? reader["Occupation"].ToString() : "",
                Category = reader["Category"] != DBNull.Value ? reader["Category"].ToString() : ""
            };
        }
        // =========================================================================
        // REAL FOREIGN KEY METHODS (Primary Key / Foreign Key in Action)
        // =========================================================================

        public static List<SchemeItem> GetAllSchemes()
        {
            var list = QueryAllSchemes(includeExtendedColumns: true);
            if (list.Count == 0)
            {
                // Ensure schema/seed data exists even if Application_Start ran prior to schema migration
                EnsureDatabaseAndTables();
                list = QueryAllSchemes(includeExtendedColumns: true);
                if (list.Count == 0)
                {
                    list = QueryAllSchemes(includeExtendedColumns: false);
                }
            }
            return list;
        }

        private static List<SchemeItem> QueryAllSchemes(bool includeExtendedColumns)
        {
            var list = new List<SchemeItem>();
            try
            {
                using (var con = GetConnection())
                {
                    string sql = includeExtendedColumns
                        ? @"SELECT SchemeId, SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink,
                                   ShortBenefit, MaxIncomeLimit, StateScope
                            FROM Schemes
                            ORDER BY SchemeId"
                        : @"SELECT SchemeId, SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink
                            FROM Schemes
                            ORDER BY SchemeId";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                string shortBenefit = reader["Category"]?.ToString() ?? "Scheme Benefit";
                                int maxIncome = 300000;
                                string stateScope = "national";

                                if (includeExtendedColumns)
                                {
                                    if (reader["ShortBenefit"] != DBNull.Value && !string.IsNullOrWhiteSpace(reader["ShortBenefit"].ToString()))
                                    {
                                        shortBenefit = reader["ShortBenefit"].ToString();
                                    }
                                    if (reader["MaxIncomeLimit"] != DBNull.Value)
                                    {
                                        maxIncome = Convert.ToInt32(reader["MaxIncomeLimit"]);
                                    }
                                    if (reader["StateScope"] != DBNull.Value && !string.IsNullOrWhiteSpace(reader["StateScope"].ToString()))
                                    {
                                        stateScope = reader["StateScope"].ToString().ToLowerInvariant();
                                    }
                                }

                                list.Add(new SchemeItem
                                {
                                    SchemeId = Convert.ToInt32(reader["SchemeId"]),
                                    SchemeName = reader["SchemeName"]?.ToString() ?? "",
                                    GujaratiName = reader["GujaratiName"] != DBNull.Value ? reader["GujaratiName"].ToString() : "",
                                    Category = reader["Category"]?.ToString() ?? "",
                                    Benefit = reader["Benefit"]?.ToString() ?? "",
                                    EligibilityCriteria = reader["EligibilityCriteria"] != DBNull.Value ? reader["EligibilityCriteria"].ToString() : "",
                                    Department = reader["Department"] != DBNull.Value ? reader["Department"].ToString() : "",
                                    ApplicationLink = reader["ApplicationLink"] != DBNull.Value ? reader["ApplicationLink"].ToString() : "",
                                    ShortBenefit = shortBenefit,
                                    MaxIncomeLimit = maxIncome,
                                    StateScope = stateScope
                                });
                            }
                        }
                    }
                }
            }
            catch
            {
            }
            return list;
        }

        public static HashSet<int> GetSavedSchemeIdsForUser(int userId)
        {
            var ids = new HashSet<int>();
            if (userId <= 0) return ids;

            try
            {
                using (var con = GetConnection())
                {
                    string sql = "SELECT SchemeId FROM SavedSchemes WHERE UserId = @UserId";
                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                ids.Add(Convert.ToInt32(reader["SchemeId"]));
                            }
                        }
                    }
                }
            }
            catch
            {
            }
            return ids;
        }

        public static bool SaveEligibilityApplication(
            int? userId,
            string applicantName,
            string gender,
            int age,
            string incomeCategory,
            string casteCategory,
            string landHolding,
            string occupation,
            string stateName,
            string houseType,
            int familySize,
            string eligibleSchemes,
            out int applicationId,
            out string errorMessage)
        {
            applicationId = 0;
            errorMessage = string.Empty;

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"
                        INSERT INTO EligibilityApplications
                        (UserId, ApplicantName, Gender, Age, IncomeCategory, CasteCategory, LandHolding, Occupation, StateName, HouseType, FamilySize, EligibleSchemes, ApplicationStatus, SubmittedAt)
                        VALUES
                        (@UserId, @ApplicantName, @Gender, @Age, @IncomeCategory, @CasteCategory, @LandHolding, @Occupation, @StateName, @HouseType, @FamilySize, @EligibleSchemes, 'Verified', GETDATE());
                        SELECT SCOPE_IDENTITY();";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId.HasValue && userId.Value > 0 ? (object)userId.Value : DBNull.Value);
                        cmd.Parameters.AddWithValue("@ApplicantName", string.IsNullOrWhiteSpace(applicantName) ? (object)DBNull.Value : applicantName.Trim());
                        cmd.Parameters.AddWithValue("@Gender", string.IsNullOrWhiteSpace(gender) ? (object)DBNull.Value : gender.Trim());
                        cmd.Parameters.AddWithValue("@Age", age > 0 ? (object)age : DBNull.Value);
                        cmd.Parameters.AddWithValue("@IncomeCategory", string.IsNullOrWhiteSpace(incomeCategory) ? (object)DBNull.Value : incomeCategory.Trim());
                        cmd.Parameters.AddWithValue("@CasteCategory", string.IsNullOrWhiteSpace(casteCategory) ? (object)DBNull.Value : casteCategory.Trim());
                        cmd.Parameters.AddWithValue("@LandHolding", string.IsNullOrWhiteSpace(landHolding) ? (object)DBNull.Value : landHolding.Trim());
                        cmd.Parameters.AddWithValue("@Occupation", string.IsNullOrWhiteSpace(occupation) ? (object)DBNull.Value : occupation.Trim());
                        cmd.Parameters.AddWithValue("@StateName", string.IsNullOrWhiteSpace(stateName) ? (object)DBNull.Value : stateName.Trim());
                        cmd.Parameters.AddWithValue("@HouseType", string.IsNullOrWhiteSpace(houseType) ? (object)DBNull.Value : houseType.Trim());
                        cmd.Parameters.AddWithValue("@FamilySize", familySize > 0 ? (object)familySize : DBNull.Value);
                        cmd.Parameters.AddWithValue("@EligibleSchemes", string.IsNullOrWhiteSpace(eligibleSchemes) ? (object)DBNull.Value : eligibleSchemes.Trim());

                        con.Open();
                        object res = cmd.ExecuteScalar();
                        if (res != null && int.TryParse(res.ToString(), out applicationId))
                        {
                            return true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }

            return false;
        }

        public static List<EligibilityApplicationItem> GetEligibilityApplicationsForUser(int userId)
        {
            var list = new List<EligibilityApplicationItem>();
            if (userId <= 0) return list;

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"
                        SELECT TOP 5 ApplicationId, UserId, ApplicantName, Gender, Age, IncomeCategory, CasteCategory,
                               LandHolding, Occupation, StateName, HouseType, FamilySize, EligibleSchemes, ApplicationStatus, SubmittedAt
                        FROM EligibilityApplications
                        WHERE UserId = @UserId
                        ORDER BY SubmittedAt DESC, ApplicationId DESC";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                list.Add(new EligibilityApplicationItem
                                {
                                    ApplicationId = Convert.ToInt32(reader["ApplicationId"]),
                                    UserId = reader["UserId"] != DBNull.Value ? Convert.ToInt32(reader["UserId"]) : 0,
                                    ApplicantName = reader["ApplicantName"] != DBNull.Value ? reader["ApplicantName"].ToString() : "",
                                    Gender = reader["Gender"] != DBNull.Value ? reader["Gender"].ToString() : "",
                                    Age = reader["Age"] != DBNull.Value ? Convert.ToInt32(reader["Age"]) : 0,
                                    IncomeCategory = reader["IncomeCategory"] != DBNull.Value ? reader["IncomeCategory"].ToString() : "",
                                    CasteCategory = reader["CasteCategory"] != DBNull.Value ? reader["CasteCategory"].ToString() : "",
                                    LandHolding = reader["LandHolding"] != DBNull.Value ? reader["LandHolding"].ToString() : "",
                                    Occupation = reader["Occupation"] != DBNull.Value ? reader["Occupation"].ToString() : "",
                                    StateName = reader["StateName"] != DBNull.Value ? reader["StateName"].ToString() : "",
                                    HouseType = reader["HouseType"] != DBNull.Value ? reader["HouseType"].ToString() : "",
                                    FamilySize = reader["FamilySize"] != DBNull.Value ? Convert.ToInt32(reader["FamilySize"]) : 0,
                                    EligibleSchemes = reader["EligibleSchemes"] != DBNull.Value ? reader["EligibleSchemes"].ToString() : "",
                                    ApplicationStatus = reader["ApplicationStatus"] != DBNull.Value ? reader["ApplicationStatus"].ToString() : "Verified",
                                    SubmittedAt = Convert.ToDateTime(reader["SubmittedAt"])
                                });
                            }
                        }
                    }
                }
            }
            catch
            {
            }

            return list;
        }

        /// <summary>
        /// Demonstrates REAL Foreign Key usage:
        /// Joins SavedSchemes (Junction Table) with Schemes via SchemeId (Foreign Key -> Primary Key)
        /// Filtered by UserId (Foreign Key -> Users Primary Key)
        /// </summary>
        public static List<SavedSchemeItem> GetSavedSchemesForUser(int userId)
        {
            var list = new List<SavedSchemeItem>();
            if (userId <= 0) return list;

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"
                        SELECT 
                            ss.SavedId,
                            ss.UserId,
                            ss.SchemeId,
                            ss.SavedAt,
                            s.SchemeName,
                            s.GujaratiName,
                            s.Category,
                            s.Benefit,
                            s.EligibilityCriteria,
                            s.Department,
                            s.ApplicationLink
                        FROM SavedSchemes ss
                        INNER JOIN Schemes s ON ss.SchemeId = s.SchemeId  -- REAL FOREIGN KEY JOIN
                        WHERE ss.UserId = @UserId                        -- MATCHING PRIMARY KEY USER ID
                        ORDER BY ss.SavedAt DESC";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        con.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                list.Add(new SavedSchemeItem
                                {
                                    SavedId = Convert.ToInt32(reader["SavedId"]),
                                    UserId = Convert.ToInt32(reader["UserId"]),
                                    SchemeId = Convert.ToInt32(reader["SchemeId"]),
                                    SavedAt = Convert.ToDateTime(reader["SavedAt"]),
                                    SchemeName = reader["SchemeName"]?.ToString() ?? "",
                                    GujaratiName = reader["GujaratiName"] != DBNull.Value ? reader["GujaratiName"].ToString() : "",
                                    Category = reader["Category"]?.ToString() ?? "",
                                    Benefit = reader["Benefit"]?.ToString() ?? "",
                                    EligibilityCriteria = reader["EligibilityCriteria"] != DBNull.Value ? reader["EligibilityCriteria"].ToString() : "",
                                    Department = reader["Department"] != DBNull.Value ? reader["Department"].ToString() : "",
                                    ApplicationLink = reader["ApplicationLink"] != DBNull.Value ? reader["ApplicationLink"].ToString() : ""
                                });
                            }
                        }
                    }
                }
            }
            catch
            {
            }
            return list;
        }

        /// <summary>
        /// Saves a scheme for a user using their Primary Keys:
        /// Inserts into SavedSchemes(UserId, SchemeId) which enforces Foreign Key integrity.
        /// </summary>
        public static bool SaveSchemeForUser(int userId, int schemeId, out string message)
        {
            message = string.Empty;
            if (userId <= 0 || schemeId <= 0)
            {
                message = "Invalid citizen or scheme reference.";
                return false;
            }

            try
            {
                using (var con = GetConnection())
                {
                    // Check if already saved
                    string checkSql = "SELECT COUNT(*) FROM SavedSchemes WHERE UserId = @UserId AND SchemeId = @SchemeId";
                    using (var checkCmd = new SqlCommand(checkSql, con))
                    {
                        checkCmd.Parameters.AddWithValue("@UserId", userId);
                        checkCmd.Parameters.AddWithValue("@SchemeId", schemeId);
                        con.Open();
                        int exists = Convert.ToInt32(checkCmd.ExecuteScalar());
                        if (exists > 0)
                        {
                            message = "This scheme is already saved in your bookmarks.";
                            return false;
                        }
                    }

                    string insertSql = "INSERT INTO SavedSchemes (UserId, SchemeId, SavedAt) VALUES (@UserId, @SchemeId, GETDATE())";
                    using (var cmd = new SqlCommand(insertSql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        cmd.Parameters.AddWithValue("@SchemeId", schemeId);
                        int rows = cmd.ExecuteNonQuery();
                        if (rows > 0)
                        {
                            message = "Scheme successfully saved to your profile.";
                            return true;
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                // Foreign key constraint violation (FK_Saved_User or FK_Saved_Scheme)
                if (ex.Number == 547)
                {
                    message = "Cannot bookmark scheme: Foreign Key constraint failed (User or Scheme does not exist in database).";
                }
                else
                {
                    message = "Database error: " + ex.Message;
                }
                return false;
            }
            catch (Exception ex)
            {
                message = ex.Message;
                return false;
            }

            return false;
        }

        public static bool RemoveSavedScheme(int userId, int schemeId)
        {
            if (userId <= 0 || schemeId <= 0) return false;
            try
            {
                using (var con = GetConnection())
                {
                    string sql = "DELETE FROM SavedSchemes WHERE UserId = @UserId AND SchemeId = @SchemeId";
                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId);
                        cmd.Parameters.AddWithValue("@SchemeId", schemeId);
                        con.Open();
                        return cmd.ExecuteNonQuery() > 0;
                    }
                }
            }
            catch
            {
                return false;
            }
        }

        public static bool SaveContactInquiry(int? userId, string name, string email, string subject, string message, out int inquiryId, out string errorMessage)
        {
            inquiryId = 0;
            errorMessage = string.Empty;

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"
                        INSERT INTO ContactInquiries (UserId, Name, Email, Subject, Message, Status, SubmittedAt)
                        VALUES (@UserId, @Name, @Email, @Subject, @Message, 'Pending', GETDATE());
                        SELECT SCOPE_IDENTITY();";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId.HasValue && userId.Value > 0 ? (object)userId.Value : DBNull.Value);
                        cmd.Parameters.AddWithValue("@Name", string.IsNullOrWhiteSpace(name) ? (object)DBNull.Value : name.Trim());
                        cmd.Parameters.AddWithValue("@Email", string.IsNullOrWhiteSpace(email) ? (object)DBNull.Value : email.Trim());
                        cmd.Parameters.AddWithValue("@Subject", string.IsNullOrWhiteSpace(subject) ? (object)DBNull.Value : subject.Trim());
                        cmd.Parameters.AddWithValue("@Message", string.IsNullOrWhiteSpace(message) ? (object)DBNull.Value : message.Trim());

                        con.Open();
                        object res = cmd.ExecuteScalar();
                        if (res != null && int.TryParse(res.ToString(), out inquiryId))
                        {
                            return true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }

            return false;
        }

        public static bool SaveFeedback(int? userId, int rating, string comments, out int feedbackId, out string errorMessage)
        {
            feedbackId = 0;
            errorMessage = string.Empty;

            if (rating < 1 || rating > 5)
            {
                errorMessage = "Please select a star rating between 1 and 5 stars.";
                return false;
            }

            if (string.IsNullOrWhiteSpace(comments))
            {
                errorMessage = "Please write your comments or suggestions.";
                return false;
            }

            try
            {
                using (var con = GetConnection())
                {
                    string sql = @"
                        INSERT INTO CitizenFeedback (UserId, Rating, Comments, SubmittedAt)
                        VALUES (@UserId, @Rating, @Comments, GETDATE());
                        SELECT SCOPE_IDENTITY();";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@UserId", userId.HasValue && userId.Value > 0 ? (object)userId.Value : DBNull.Value);
                        cmd.Parameters.AddWithValue("@Rating", rating);
                        cmd.Parameters.AddWithValue("@Comments", comments.Trim());

                        con.Open();
                        object res = cmd.ExecuteScalar();
                        if (res != null && int.TryParse(res.ToString(), out feedbackId))
                        {
                            return true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }

            return false;
        }
    }

    public class UserProfile
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string Mobile { get; set; }
        public string AadhaarNumber { get; set; }
        public string Gender { get; set; }
        public string DateOfBirth { get; set; }
        public string Address { get; set; }
        public string District { get; set; }
        public string Taluka { get; set; }
        public string Pincode { get; set; }
        public string Occupation { get; set; }
        public string Category { get; set; }
    }

    public class SchemeItem
    {
        public int SchemeId { get; set; }
        public string SchemeName { get; set; }
        public string GujaratiName { get; set; }
        public string Category { get; set; }
        public string Benefit { get; set; }
        public string EligibilityCriteria { get; set; }
        public string Department { get; set; }
        public string ApplicationLink { get; set; }
        public string ShortBenefit { get; set; }
        public int MaxIncomeLimit { get; set; }
        public string StateScope { get; set; }
    }

    public class SavedSchemeItem : SchemeItem
    {
        public int SavedId { get; set; }
        public int UserId { get; set; }
        public DateTime SavedAt { get; set; }
    }

    public class EligibilityApplicationItem
    {
        public int ApplicationId { get; set; }
        public int UserId { get; set; }
        public string ApplicantName { get; set; }
        public string Gender { get; set; }
        public int Age { get; set; }
        public string IncomeCategory { get; set; }
        public string CasteCategory { get; set; }
        public string LandHolding { get; set; }
        public string Occupation { get; set; }
        public string StateName { get; set; }
        public string HouseType { get; set; }
        public int FamilySize { get; set; }
        public string EligibleSchemes { get; set; }
        public string ApplicationStatus { get; set; }
        public DateTime SubmittedAt { get; set; }
    }
}
