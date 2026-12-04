-- =====================================================================
-- GRAM SAHAYAK - OFFICIAL DATABASE SCHEMA & SEED DATA
-- Database: GramSahayakDB
-- Compatible with SQL Server 2012+ / SQL Server Express / LocalDB
-- =====================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'GramSahayakDB')
BEGIN
    CREATE DATABASE GramSahayakDB;
END
GO

USE GramSahayakDB;
GO

-- 1. USERS TABLE (Citizen & CSC Profile Management)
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
END
GO

-- Ensure new columns exist if table was already created
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'AadhaarNumber')
BEGIN
    ALTER TABLE Users ADD AadhaarNumber NVARCHAR(20) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Gender')
BEGIN
    ALTER TABLE Users ADD Gender NVARCHAR(20) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'DateOfBirth')
BEGIN
    ALTER TABLE Users ADD DateOfBirth NVARCHAR(30) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Address')
BEGIN
    ALTER TABLE Users ADD Address NVARCHAR(300) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'District')
BEGIN
    ALTER TABLE Users ADD District NVARCHAR(100) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Taluka')
BEGIN
    ALTER TABLE Users ADD Taluka NVARCHAR(100) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Pincode')
BEGIN
    ALTER TABLE Users ADD Pincode NVARCHAR(10) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Occupation')
BEGIN
    ALTER TABLE Users ADD Occupation NVARCHAR(100) NULL;
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'Category')
BEGIN
    ALTER TABLE Users ADD Category NVARCHAR(50) NULL;
END
GO

-- Ensure unique constraint on Mobile
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UQ_Users_Mobile' AND object_id = OBJECT_ID('Users'))
BEGIN
    ALTER TABLE Users ADD CONSTRAINT UQ_Users_Mobile UNIQUE (Mobile);
END
GO

-- Ensure unique filtered index on AadhaarNumber (allows NULL/empty, but strictly unique if entered)
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UQ_Users_Aadhaar' AND object_id = OBJECT_ID('Users'))
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UQ_Users_Aadhaar 
    ON Users(AadhaarNumber) 
    WHERE AadhaarNumber IS NOT NULL AND AadhaarNumber <> '';
END
GO

-- 2. SCHEMES TABLE (Central & Gujarat State Welfare Schemes)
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
        ShortBenefit NVARCHAR(120) NULL,
        MaxIncomeLimit INT NULL,
        StateScope NVARCHAR(50) NULL,
        CreatedAt DATETIME DEFAULT GETDATE()
    );

    -- Seed Central & Gujarat Schemes
    INSERT INTO Schemes (SchemeName, GujaratiName, Category, Benefit, EligibilityCriteria, Department, ApplicationLink, ShortBenefit, MaxIncomeLimit, StateScope)
    VALUES 
    (N'PM Kisan Samman Nidhi', N'પીએમ કિસાન સન્માન નિધિ', N'Agriculture', N'Rs. 6,000 per year in 3 direct DBT installments', N'Landholding farmer family with valid 7/12 & Aadhaar', N'Ministry of Agriculture', N'https://pmkisan.gov.in', N'₹6,000 / year', 250000, N'national'),
    (N'Ayushman Bharat PM-JAY', N'આયુષ્માન ભારત યોજના', N'Healthcare', N'Cashless medical treatment up to Rs. 5 Lakh per year', N'SECC 2011 identified families & BPL card holders', N'Ministry of Health', N'https://pmjay.gov.in', N'Up to ₹5 lakh', 250000, N'national'),
    (N'PM Awas Yojana (Gramin)', N'પ્રધાનમંત્રી આવાસ યોજના (ગ્રામીણ)', N'Housing', N'Financial assistance up to Rs. 1,20,000 for pukka house', N'Rural families without pucca house', N'Ministry of Rural Development', N'https://pmayg.nic.in', N'Housing assistance', 300000, N'national'),
    (N'Sukanya Samriddhi Yojana', N'સુકન્યા સમૃદ્ધિ યોજના', N'Women', N'High-interest tax-free savings for girl child education', N'Girl child below 10 years of age', N'Ministry of Finance', N'https://www.nsiindia.gov.in/', N'Long-term savings', 300000, N'national'),
    (N'Mukhyamantri Amrutam (MA) Yojana', N'મુખ્યમંત્રી અમૃતમ (મા) યોજના', N'Healthcare', N'Cashless healthcare cover up to Rs. 5,00,000 per family', N'Annual family income less than Rs. 4,00,000 in Gujarat', N'Health Dept, Govt of Gujarat', N'https://magujarat.com', N'Up to ₹5 lakh', 400000, N'gujarat'),
    (N'Kisan Credit Card (KCC)', N'કિસાન ક્રેડિટ કાર્ડ', N'Agriculture', N'Low-interest short-term agricultural credit up to 3 Lakh', N'Farmers, fishers, and animal husbandry cultivators', N'Ministry of Agriculture', N'https://pmkisan.gov.in', N'Up to ₹3 lakh credit', 500000, N'national'),
    (N'PM Shram Yogi Maandhan', N'પ્રધાનમંત્રી શ્રમ યોગી માનધન', N'Pension', N'Voluntary contributory monthly pension of Rs. 3,000 after age 60', N'Unorganised workers aged 18-40 with monthly income up to Rs. 15,000', N'Ministry of Labour', N'https://maandhan.in/', N'Monthly pension', 250000, N'national'),
    (N'Post Matric Scholarship', N'પોસ્ટ મેટ્રિક શિષ્યવૃત્તિ', N'Education', N'Tuition fee and maintenance scholarship assistance for eligible students', N'Students studying post-matric courses meeting income & category norms', N'Social Justice & Education Dept', N'https://scholarships.gov.in/', N'Education assistance', 250000, N'gujarat'),
    (N'National Social Assistance Programme', N'રાષ્ટ્રીય સામાજિક સહાય કાર્યક્રમ', N'Senior', N'Social pension support for senior citizens, widows, and persons with disability', N'BPL elderly citizens aged 60+ and eligible vulnerable households', N'Ministry of Rural Development', N'https://nsap.nic.in/', N'Pension support', 250000, N'national'),
    (N'Pradhan Mantri Fasal Bima Yojana', N'પ્રધાનમંત્રી ફસલ વીમા યોજના', N'Agriculture', N'Comprehensive crop insurance against natural calamities and crop loss', N'Loanee and non-loanee farmers cultivating notified crops', N'Ministry of Agriculture', N'https://pmfby.gov.in/', N'Crop insurance', 500000, N'national'),
    (N'Pradhan Mantri Ujjwala Yojana', N'પ્રધાનમંત્રી ઉજ્જવલા યોજના', N'Women', N'Clean cooking LPG connection support for women from low-income households', N'Adult women from BPL / SECC / priority ration card households', N'Ministry of Petroleum & Natural Gas', N'https://www.pmuy.gov.in/', N'LPG connection support', 300000, N'national');
END
GO

-- 3. ELIGIBILITY APPLICATIONS TABLE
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
        EligibleSchemes NVARCHAR(MAX) NULL,
        ApplicationStatus NVARCHAR(50) DEFAULT 'Verified',
        SubmittedAt DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_App_User FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL
    );
END
GO

-- 4. CONTACT & CITIZEN INQUIRIES TABLE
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
        SubmittedAt DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_Inquiry_User FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL
    );
END
GO

-- Ensure Foreign Key exists on ContactInquiries if table already exists
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Inquiry_User')
BEGIN
    ALTER TABLE ContactInquiries ADD CONSTRAINT FK_Inquiry_User 
    FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL;
END
GO

-- 5. SAVED SCHEMES (User Bookmark list - REAL FOREIGN KEY JUNCTION TABLE)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'SavedSchemes')
BEGIN
    CREATE TABLE SavedSchemes (
        SavedId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL,
        SchemeId INT NOT NULL,
        SavedAt DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_Saved_User FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE,
        CONSTRAINT FK_Saved_Scheme FOREIGN KEY (SchemeId) REFERENCES Schemes(SchemeId) ON DELETE CASCADE,
        CONSTRAINT UQ_Saved_User_Scheme UNIQUE (UserId, SchemeId)
    );
END
GO

-- Ensure Foreign Keys and Unique constraint exist on SavedSchemes if table was already created
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Saved_User')
BEGIN
    ALTER TABLE SavedSchemes ADD CONSTRAINT FK_Saved_User 
    FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE;
END
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Saved_Scheme')
BEGIN
    ALTER TABLE SavedSchemes ADD CONSTRAINT FK_Saved_Scheme 
    FOREIGN KEY (SchemeId) REFERENCES Schemes(SchemeId) ON DELETE CASCADE;
END
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'UQ_Saved_User_Scheme' AND object_id = OBJECT_ID('SavedSchemes'))
BEGIN
    ALTER TABLE SavedSchemes ADD CONSTRAINT UQ_Saved_User_Scheme UNIQUE (UserId, SchemeId);
END
GO

-- 6. CITIZEN FEEDBACK TABLE (Experience Ratings & Comments)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'CitizenFeedback')
BEGIN
    CREATE TABLE CitizenFeedback (
        FeedbackId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NULL,
        Rating INT NOT NULL,
        Comments NVARCHAR(MAX) NOT NULL,
        SubmittedAt DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_Feedback_User FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL
    );
END
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_Feedback_User')
BEGIN
    ALTER TABLE CitizenFeedback ADD CONSTRAINT FK_Feedback_User 
    FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE SET NULL;
END
GO

-- 7. PASSWORD RESET OTP TABLE (Email OTP Verification for Forgot Password)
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
        CreatedAt DATETIME DEFAULT GETDATE(),
        CONSTRAINT FK_PasswordResetOtps_User FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE
    );
END
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_PasswordResetOtps_User')
BEGIN
    ALTER TABLE PasswordResetOtps ADD CONSTRAINT FK_PasswordResetOtps_User
    FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE;
END
GO




