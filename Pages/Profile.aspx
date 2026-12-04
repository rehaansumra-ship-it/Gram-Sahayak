<%@ Page Title="Citizen Profile & Aadhaar Management - Gram Sahayak" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="gram_sahayak.Pages.Profile" %>

<asp:Content ID="ProfileHead" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Profile.css" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="ProfileBody" ContentPlaceHolderID="MainContent" runat="server">

    <!-- SUB-BAR / BREADCRUMBS -->
    <div class="profile-subbar">
        <div class="profile-subbar-container">
            <nav class="breadcrumb-nav" aria-label="breadcrumb">
                <a href="<%= ResolveUrl("~/Pages/Home.aspx") %>">Home</a>
                <span class="bc-sep">/</span>
                <a href="<%= ResolveUrl("~/Pages/Home.aspx") %>">Citizen Portal</a>
                <span class="bc-sep">/</span>
                <span class="bc-current">My Profile &amp; Aadhaar (પ્રોફાઇલ અને આધાર)</span>
            </nav>

            <div class="official-citizen-badge">
                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                <span>Jan Parichay &bull; સરકારી નોંધાયેલ નાગરિક</span>
            </div>
        </div>
    </div>

    <!-- MAIN PROFILE SECTION -->
    <div class="profile-main-section">
        <div class="profile-layout-container">

            <!-- LEFT SIDEBAR: Citizen Identity, Aadhaar Status & Dedicated Logout -->
            <aside class="profile-sidebar-card">
                
                <!-- Avatar & Name -->
                <div class="profile-avatar-wrap">
                    <div class="profile-avatar-circle">
                        <asp:Literal ID="litAvatarInitials" runat="server" Text="GS" />
                    </div>
                    <h2 class="profile-name">
                        <asp:Literal ID="litSidebarName" runat="server" Text="Citizen" />
                    </h2>
                    <p class="profile-subtitle">
                        <asp:Literal ID="litSidebarEmail" runat="server" Text="citizen@gujarat.gov.in" />
                    </p>
                    <span class="profile-status-pill">
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="20 6 9 17 4 12"></polyline></svg>
                        <span>Active Account &bull; સક્રિય ખાતું</span>
                    </span>
                </div>

                <!-- Aadhaar Status Overview -->
                <div class="aadhaar-status-box">
                    <div class="aadhaar-status-title">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="16" rx="2"></rect><line x1="7" y1="8" x2="17" y2="8"></line><line x1="7" y1="12" x2="17" y2="12"></line><line x1="7" y1="16" x2="11" y2="16"></line></svg>
                        <span>Aadhaar Link Status (આધાર સ્થિતિ)</span>
                    </div>
                    <asp:Panel ID="pnlAadhaarLinked" runat="server" Visible="false">
                        <div class="aadhaar-status-number">
                            <asp:Literal ID="litAadhaarDisplay" runat="server" Text="XXXX-XXXX-1234" />
                        </div>
                        <div style="font-size: 11.5px; color: #047857; margin-top: 4px; font-weight: 600;">
                            ✔ Verified for DBT Scheme Benefits
                        </div>
                    </asp:Panel>
                    <asp:Panel ID="pnlAadhaarNotLinked" runat="server">
                        <div class="aadhaar-status-notlinked">
                            ⚠ Aadhaar Card Not Added
                        </div>
                        <div style="font-size: 11.5px; color: #64748b; margin-top: 4px;">
                            Enter your 12-digit Aadhaar below to unlock instant scheme eligibility verification.
                        </div>
                    </asp:Panel>
                </div>

                <!-- Sidebar Metadata -->
                <div class="sidebar-meta-list">
                    <div class="sidebar-meta-item">
                        <span class="sidebar-meta-label">Citizen ID</span>
                        <span class="sidebar-meta-val">#GS-<asp:Literal ID="litSidebarUserId" runat="server" Text="0000" /></span>
                    </div>
                    <div class="sidebar-meta-item">
                        <span class="sidebar-meta-label">Portal Role</span>
                        <span class="sidebar-meta-val">Citizen / નાગરિક</span>
                    </div>
                    <div class="sidebar-meta-item">
                        <span class="sidebar-meta-label">Primary District</span>
                        <span class="sidebar-meta-val"><asp:Literal ID="litSidebarDistrict" runat="server" Text="Gujarat" /></span>
                    </div>
                </div>

                <!-- DEDICATED LOGOUT ACTION (Only place user can log out) -->
                <div class="profile-logout-section">
                    <asp:Button ID="btnLogout" runat="server"
                        Text="Log Out (સુરક્ષિત લોગ આઉટ)"
                        CssClass="btn-profile-logout"
                        CausesValidation="false"
                        OnClick="btnLogout_Click" />
                    <p class="logout-security-note">
                        Sign out safely when using a shared village computer or CSC terminal.
                    </p>
                </div>

            </aside>

            <!-- RIGHT COLUMN: Edit Profile Form -->
            <section class="profile-content-card">

                <div class="profile-card-header">
                    <h1 class="profile-title">Citizen Profile &amp; Aadhaar Card</h1>
                    <p class="profile-desc">
                        Manage your personal details, update your email, and add or change your 12-digit Aadhaar Card number for DBT scheme sanctions.
                    </p>
                </div>

                <!-- Feedback alert message -->
                <asp:Panel ID="pnlProfileFeedback" runat="server" Visible="false" CssClass="profile-feedback-box profile-feedback-success">
                    <asp:Literal ID="litProfileFeedback" runat="server" />
                </asp:Panel>

                <!-- SECTION 1: Identity & Credentials -->
                <div class="form-section-title">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                    <span>1. Basic Identity &amp; Account (ઓળખ અને ખાતાની માહિતી)</span>
                </div>

                <div class="form-grid-2col">
                    <!-- Full Name -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtFullName.ClientID %>">
                            Full Name (પૂરું નામ) <span style="color: #dc2626;">*</span>
                        </label>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="profile-form-control" placeholder="Enter full name as per Aadhaar" />
                        <asp:RequiredFieldValidator ID="rfvFullName" runat="server"
                            ControlToValidate="txtFullName"
                            ErrorMessage="Full Name is required."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                    </div>

                    <!-- Email Address -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtEmail.ClientID %>">
                            Email Address (ઈમેલ) <span style="color: #dc2626;">*</span>
                        </label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="profile-form-control" TextMode="Email" placeholder="yourname@example.com" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Email Address is required."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                            ErrorMessage="Please enter a valid email address."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                    </div>

                    <!-- Mobile Number -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtMobile.ClientID %>">
                            Mobile Number (મોબાઇલ નંબર) <span style="color: #dc2626;">*</span>
                        </label>
                        <asp:TextBox ID="txtMobile" runat="server" CssClass="profile-form-control" MaxLength="10" placeholder="10-digit mobile number" />
                        <asp:RequiredFieldValidator ID="rfvMobile" runat="server"
                            ControlToValidate="txtMobile"
                            ErrorMessage="Mobile number is required."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revMobile" runat="server"
                            ControlToValidate="txtMobile"
                            ValidationExpression="^[6-9]\d{9}$"
                            ErrorMessage="Enter a valid 10-digit Indian mobile number."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                    </div>

                    <!-- Aadhaar Card Number (Can Add and Change anytime) -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtAadhaar.ClientID %>">
                            Aadhaar Card Number (આધાર કાર્ડ નંબર)
                        </label>
                        <asp:TextBox ID="txtAadhaar" runat="server" CssClass="profile-form-control" MaxLength="12" placeholder="Enter 12-digit Aadhaar number" />
                        <span class="field-help-text">
                            UIDAI 12 digits without spaces or dashes. You can add or update this anytime.
                        </span>
                        <asp:RegularExpressionValidator ID="revAadhaar" runat="server"
                            ControlToValidate="txtAadhaar"
                            ValidationExpression="^$|^\d{12}$"
                            ErrorMessage="Aadhaar Card Number must be exactly 12 digits."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                    </div>
                </div>

                <!-- SECTION 2: Demographics & Personal Details -->
                <div class="form-section-title">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                    <span>2. Personal &amp; Demographic Information (વ્યક્તિગત અને વસ્તીવિષયક વિગતો)</span>
                </div>

                <div class="form-grid-2col">
                    <!-- Gender -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= ddlGender.ClientID %>">
                            Gender (જાતિ)
                        </label>
                        <asp:DropDownList ID="ddlGender" runat="server" CssClass="profile-form-control">
                            <asp:ListItem Value="" Text="-- Select Gender --" />
                            <asp:ListItem Value="Male" Text="Male (પુરુષ)" />
                            <asp:ListItem Value="Female" Text="Female (મહિલા)" />
                            <asp:ListItem Value="Other" Text="Other (અન્ય)" />
                        </asp:DropDownList>
                    </div>

                    <!-- Date of Birth -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtDOB.ClientID %>">
                            Date of Birth (જન્મ તારીખ)
                        </label>
                        <asp:TextBox ID="txtDOB" runat="server" CssClass="profile-form-control" TextMode="Date" />
                    </div>

                    <!-- Category / Social Group -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= ddlCategory.ClientID %>">
                            Category / Social Group (સામાજિક વર્ગ)
                        </label>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="profile-form-control">
                            <asp:ListItem Value="" Text="-- Select Category --" />
                            <asp:ListItem Value="General" Text="General (સામાન્ય)" />
                            <asp:ListItem Value="OBC" Text="OBC / SEBC (સામાજિક અને શૈક્ષણિક પછાત)" />
                            <asp:ListItem Value="SC" Text="SC (અનુસૂચિત જાતિ)" />
                            <asp:ListItem Value="ST" Text="ST (અનુસૂચિત જનજાતિ)" />
                            <asp:ListItem Value="EWS" Text="EWS (આર્થિક નબળા વર્ગ)" />
                        </asp:DropDownList>
                    </div>

                    <!-- Primary Occupation -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= ddlOccupation.ClientID %>">
                            Primary Occupation (મુખ્ય વ્યવસાય)
                        </label>
                        <asp:DropDownList ID="ddlOccupation" runat="server" CssClass="profile-form-control">
                            <asp:ListItem Value="" Text="-- Select Occupation --" />
                            <asp:ListItem Value="Farmer" Text="Farmer / Agriculturist (ખેડૂત)" />
                            <asp:ListItem Value="Agricultural Laborer" Text="Agricultural Laborer (ખેતમજૂર)" />
                            <asp:ListItem Value="Artisan / Weaver" Text="Artisan / Weaver (કારીગર / વણકર)" />
                            <asp:ListItem Value="Small Business / Shopkeeper" Text="Small Business / Shopkeeper (નાનો વેપારી)" />
                            <asp:ListItem Value="Self Employed" Text="Self Employed (સ્વ-રોજગારી)" />
                            <asp:ListItem Value="Student" Text="Student (વિદ્યાર્થી)" />
                            <asp:ListItem Value="Homemaker" Text="Homemaker (ગૃહિણી)" />
                            <asp:ListItem Value="Senior Citizen / Retired" Text="Senior Citizen / Retired (વરિષ્ઠ નાગરિક)" />
                            <asp:ListItem Value="Other" Text="Other (અન્ય)" />
                        </asp:DropDownList>
                    </div>
                </div>

                <!-- SECTION 3: Residential Address -->
                <div class="form-section-title">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
                    <span>3. Residential Address (સરનામું અને રહેઠાણ વિગત)</span>
                </div>

                <div class="form-grid-2col">
                    <!-- Street / Village Address -->
                    <div class="profile-form-group form-col-full">
                        <label class="profile-form-label" for="<%= txtAddress.ClientID %>">
                            House No / Street / Village (ઘર નં. / મહોલ્લો / ગામ)
                        </label>
                        <asp:TextBox ID="txtAddress" runat="server" CssClass="profile-form-control" TextMode="MultiLine" Rows="2" placeholder="Enter complete residential address" />
                    </div>

                    <!-- District -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= ddlDistrict.ClientID %>">
                            District (જિલ્લો)
                        </label>
                        <asp:DropDownList ID="ddlDistrict" runat="server" CssClass="profile-form-control">
                            <asp:ListItem Value="" Text="-- Select Gujarat District --" />
                            <asp:ListItem Value="Ahmedabad" Text="Ahmedabad (અમદાવાદ)" />
                            <asp:ListItem Value="Amreli" Text="Amreli (અમરેલી)" />
                            <asp:ListItem Value="Anand" Text="Anand (આણંદ)" />
                            <asp:ListItem Value="Aravalli" Text="Aravalli (અરવલ્લી)" />
                            <asp:ListItem Value="Banaskantha" Text="Banaskantha (બનાસકાંઠા)" />
                            <asp:ListItem Value="Bharuch" Text="Bharuch (ભરૂચ)" />
                            <asp:ListItem Value="Bhavnagar" Text="Bhavnagar (ભાવનગર)" />
                            <asp:ListItem Value="Botad" Text="Botad (બોટાદ)" />
                            <asp:ListItem Value="Chhota Udaipur" Text="Chhota Udaipur (છોટા ઉદેપુર)" />
                            <asp:ListItem Value="Dahod" Text="Dahod (દાહોદ)" />
                            <asp:ListItem Value="Dang" Text="Dang (ડાંગ)" />
                            <asp:ListItem Value="Devbhumi Dwarka" Text="Devbhumi Dwarka (દેવભૂમિ દ્વારકા)" />
                            <asp:ListItem Value="Gandhinagar" Text="Gandhinagar (ગાંધીનગર)" />
                            <asp:ListItem Value="Gir Somnath" Text="Gir Somnath (ગીર સોમનાથ)" />
                            <asp:ListItem Value="Jamnagar" Text="Jamnagar (જામનગર)" />
                            <asp:ListItem Value="Junagadh" Text="Junagadh (જૂનાગઢ)" />
                            <asp:ListItem Value="Kheda" Text="Kheda (ખેડા)" />
                            <asp:ListItem Value="Kutch" Text="Kutch (કચ્છ)" />
                            <asp:ListItem Value="Mahisagar" Text="Mahisagar (મહીસાગર)" />
                            <asp:ListItem Value="Mehsana" Text="Mehsana (મહેસાણા)" />
                            <asp:ListItem Value="Morbi" Text="Morbi (મોરબી)" />
                            <asp:ListItem Value="Narmada" Text="Narmada (નર્મદા)" />
                            <asp:ListItem Value="Navsari" Text="Navsari (નવસારી)" />
                            <asp:ListItem Value="Panchmahal" Text="Panchmahal (પંચમહાલ)" />
                            <asp:ListItem Value="Patan" Text="Patan (પાટણ)" />
                            <asp:ListItem Value="Porbandar" Text="Porbandar (પોરબંદર)" />
                            <asp:ListItem Value="Rajkot" Text="Rajkot (રાજકોટ)" />
                            <asp:ListItem Value="Sabarkantha" Text="Sabarkantha (સાબરકાંઠા)" />
                            <asp:ListItem Value="Surat" Text="Surat (સુરત)" />
                            <asp:ListItem Value="Surendranagar" Text="Surendranagar (સુરેન્દ્રનગર)" />
                            <asp:ListItem Value="Tapi" Text="Tapi (તાપી)" />
                            <asp:ListItem Value="Vadodara" Text="Vadodara (વડોદરા)" />
                            <asp:ListItem Value="Valsad" Text="Valsad (વલસાડ)" />
                        </asp:DropDownList>
                    </div>

                    <!-- Taluka / Block -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtTaluka.ClientID %>">
                            Taluka / Block (તાલુકો)
                        </label>
                        <asp:TextBox ID="txtTaluka" runat="server" CssClass="profile-form-control" placeholder="Enter taluka / block name" />
                    </div>

                    <!-- Pincode -->
                    <div class="profile-form-group">
                        <label class="profile-form-label" for="<%= txtPincode.ClientID %>">
                            Pincode (પિનકોડ)
                        </label>
                        <asp:TextBox ID="txtPincode" runat="server" CssClass="profile-form-control" MaxLength="6" placeholder="6-digit PIN code" />
                        <asp:RegularExpressionValidator ID="revPincode" runat="server"
                            ControlToValidate="txtPincode"
                            ValidationExpression="^$|^\d{6}$"
                            ErrorMessage="PIN code must be a 6-digit number."
                            ValidationGroup="ProfileGroup"
                            CssClass="profile-error-text"
                            Display="Dynamic" />
                    </div>
                </div>

                <!-- SECTION 4: Saved Welfare Schemes (Primary Key / Foreign Key in Action) -->
                <div class="form-section-title" style="margin-top: 36px;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"></path></svg>
                    <span>4. Saved Welfare Schemes (સાચવેલી યોજનાઓ — Relational Foreign Key)</span>
                </div>

                <div class="db-relation-info-box" style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 12px 16px; margin-bottom: 20px; font-size: 13px; color: #166534;">
                    <strong>Relational Database in Action:</strong> These schemes are stored in the <code>SavedSchemes</code> table, linking your Primary Key <code>UserId</code> to each scheme's Primary Key <code>SchemeId</code> using Foreign Keys (<code>FK_Saved_User</code> &amp; <code>FK_Saved_Scheme</code>).
                </div>

                <asp:Panel ID="pnlSavedFeedback" runat="server" Visible="false" CssClass="profile-feedback-box" style="margin-bottom: 16px;">
                    <asp:Literal ID="litSavedFeedback" runat="server" />
                </asp:Panel>

                <!-- Quick Bookmark Form -->
                <div class="quick-bookmark-box" style="background: #f8fafc; border: 1px dashed #cbd5e1; border-radius: 8px; padding: 16px; margin-bottom: 20px;">
                    <label style="font-weight: 600; font-size: 13px; color: #334155; display: block; margin-bottom: 8px;">
                        Quick Save a Scheme to Your Profile (યોજના બુકમાર્ક કરો):
                    </label>
                    <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                        <asp:DropDownList ID="ddlAvailableSchemes" runat="server" CssClass="profile-form-control" style="flex: 1; min-width: 260px;" />
                        <asp:Button ID="btnQuickSaveScheme" runat="server" Text="+ Save Scheme" CssClass="btn-profile-save" style="padding: 10px 20px; font-size: 13px;" OnClick="btnQuickSaveScheme_Click" CausesValidation="false" />
                    </div>
                </div>

                <!-- Saved Schemes List / Empty State -->
                <asp:Panel ID="pnlNoSavedSchemes" runat="server" Visible="true" style="text-align: center; padding: 24px 16px; background: #fafafa; border-radius: 8px; border: 1px solid #f1f5f9; color: #64748b; font-size: 13.5px;">
                    <p style="margin: 0 0 8px;">No schemes bookmarked yet.</p>
                    <span style="font-size: 12.5px; color: #94a3b8;">Use the dropdown above to save a scheme and test the database Foreign Key relation.</span>
                </asp:Panel>

                <asp:Repeater ID="rptSavedSchemes" runat="server" OnItemCommand="rptSavedSchemes_ItemCommand">
                    <HeaderTemplate>
                        <div class="saved-schemes-grid" style="display: flex; flex-direction: column; gap: 12px; margin-bottom: 20px;">
                    </HeaderTemplate>
                    <ItemTemplate>
                        <div class="saved-scheme-card" style="border: 1px solid #e2e8f0; border-radius: 8px; padding: 16px; background: #ffffff; display: flex; justify-content: space-between; align-items: center; gap: 16px; flex-wrap: wrap;">
                            <div style="flex: 1; min-width: 250px;">
                                <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 4px;">
                                    <span style="font-size: 11px; font-weight: 700; text-transform: uppercase; padding: 2px 8px; background: #e0f2fe; color: #0369a1; border-radius: 4px;">
                                        <%# Eval("Category") %>
                                    </span>
                                    <span style="font-size: 11px; color: #94a3b8;">
                                        Scheme #<%# Eval("SchemeId") %> &bull; Saved on <%# Eval("SavedAt", "{0:dd MMM yyyy}") %>
                                    </span>
                                </div>
                                <h4 style="margin: 0 0 4px; font-size: 15px; color: #0f172a; font-weight: 600;">
                                    <%# Eval("SchemeName") %> <span style="font-weight: normal; color: #475569; font-size: 13px;">(<%# Eval("GujaratiName") %>)</span>
                                </h4>
                                <p style="margin: 0 0 6px; font-size: 13px; color: #334155;">
                                    <%# Eval("Benefit") %>
                                </p>
                                <a href='<%# Eval("ApplicationLink") %>' target="_blank" rel="noopener noreferrer" style="font-size: 12.5px; color: #047857; text-decoration: none; font-weight: 600;">
                                    Official Portal &rarr;
                                </a>
                            </div>
                            <div>
                                <asp:LinkButton ID="btnRemoveScheme" runat="server"
                                    CommandName="RemoveScheme"
                                    CommandArgument='<%# Eval("SchemeId") %>'
                                    CssClass="btn-remove-saved"
                                    style="padding: 6px 14px; background: #fee2e2; color: #b91c1c; border-radius: 6px; font-size: 12px; font-weight: 600; text-decoration: none; display: inline-block; border: 1px solid #fca5a5;"
                                    OnClientClick="return confirm('Remove this scheme from your saved list?');"
                                    CausesValidation="false">
                                    Remove &times;
                                </asp:LinkButton>
                            </div>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate>
                        </div>
                    </FooterTemplate>
                </asp:Repeater>

                <!-- SECTION 5: Recent Eligibility Checks (Database History) -->
                <div class="form-section-title" style="margin-top: 32px;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 11l3 3L22 4"></path><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path></svg>
                    <span>5. Recent Eligibility Checks (પાત્રતા તપાસ ઇતિહાસ)</span>
                </div>

                <asp:Panel ID="pnlNoEligibilityHistory" runat="server" Visible="true" style="text-align: center; padding: 20px 16px; background: #fafafa; border-radius: 8px; border: 1px solid #f1f5f9; color: #64748b; font-size: 13.5px; margin-bottom: 24px;">
                    <p style="margin: 0 0 6px;">No eligibility checks recorded yet.</p>
                    <a href="<%= ResolveUrl("~/Pages/Checkeligibility.aspx") %>" style="color: #047857; font-weight: 600; text-decoration: none;">Run an Eligibility Check &rarr;</a>
                </asp:Panel>

                <asp:Repeater ID="rptEligibilityHistory" runat="server">
                    <HeaderTemplate>
                        <div style="display: flex; flex-direction: column; gap: 10px; margin-bottom: 24px;">
                    </HeaderTemplate>
                    <ItemTemplate>
                        <div style="border: 1px solid #e2e8f0; border-radius: 8px; padding: 14px 16px; background: #ffffff;">
                            <div style="display: flex; justify-content: space-between; align-items: center; gap: 10px; flex-wrap: wrap; margin-bottom: 6px;">
                                <strong style="font-size: 13.5px; color: #0f172a;">
                                    Ref #GS-ELIG-2026-<%# Convert.ToInt32(Eval("ApplicationId")).ToString("D4") %>
                                </strong>
                                <span style="font-size: 12px; color: #64748b;">
                                    <%# Eval("SubmittedAt", "{0:dd MMM yyyy, hh:mm tt}") %> &bull; Status: <strong style="color:#047857;"><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("ApplicationStatus"))) %></strong>
                                </span>
                            </div>
                            <div style="font-size: 12.5px; color: #475569; margin-bottom: 4px;">
                                Age: <%# Eval("Age") %> &bull; Category: <%# HttpUtility.HtmlEncode(Convert.ToString(Eval("CasteCategory"))) %> &bull; Income: <%# HttpUtility.HtmlEncode(Convert.ToString(Eval("IncomeCategory"))) %>
                            </div>
                            <div style="font-size: 13px; color: #1e293b;">
                                <strong>Matched Schemes:</strong> <%# HttpUtility.HtmlEncode(Convert.ToString(Eval("EligibleSchemes"))) %>
                            </div>
                        </div>
                    </ItemTemplate>
                    <FooterTemplate>
                        </div>
                    </FooterTemplate>
                </asp:Repeater>

                <!-- ACTION BUTTONS -->
                <div class="profile-actions-row">
                    <a href="<%= ResolveUrl("~/Pages/Home.aspx") %>" style="color: #64748b; font-size: 13.5px; text-decoration: none; font-weight: 500;">
                        Cancel (રદ કરો)
                    </a>
                    <asp:Button ID="btnSaveProfile" runat="server"
                        Text="Save Changes (માહિતી સાચવો)"
                        CssClass="btn-profile-save"
                        ValidationGroup="ProfileGroup"
                        OnClick="btnSaveProfile_Click" />
                </div>

            </section>

        </div>
    </div>

</asp:Content>
