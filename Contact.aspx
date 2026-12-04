<%@ Page Title="District Government Office & Support Desk" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Contact.aspx.cs" Inherits="gram_sahayak.Contact" %>

<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="Content/Contact.css" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

<div class="contact-page">
    <div class="contact-container">

        <div class="contact-header">
            <span class="contact-badge">Official Administration Support</span>
            <h1>District Government Office &amp; Civic Support Desk</h1>
            <p>
                જિલ્લા કચેરી અને નાગરિક સહાયતા કેન્દ્ર &bull; Direct access to Gujarat Collectorates, Taluka Development Offices (TDO), and online grievance submission.
            </p>
        </div>

        <div class="contact-layout">

            <!-- LEFT MAIN: Online Inquiry & Grievance Submission -->
            <div class="contact-main">

                <div class="contact-card">
                    <h2>
                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="color: #2563eb;"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path><polyline points="22,6 12,13 2,6"></polyline></svg>
                        Submit Citizen Inquiry or Scheme Grievance (અરજી / ફરિયાદ મોકલો)
                    </h2>
                    <p class="contact-card-sub">
                        Submit your questions or scheme discrepancies directly to district civic administrators. You will receive an official tracking ticket ID.
                    </p>

                    <!-- Feedback notification -->
                    <asp:Panel ID="pnlInquiryFeedback" runat="server" Visible="false" CssClass="contact-feedback-box">
                        <asp:Literal ID="litInquiryFeedback" runat="server" />
                    </asp:Panel>

                    <div class="contact-form-grid">
                        <!-- Full Name -->
                        <div class="contact-form-group">
                            <label class="contact-label" for="<%= txtContactName.ClientID %>">Full Name (પૂરું નામ) *</label>
                            <asp:TextBox ID="txtContactName" runat="server" CssClass="contact-input" placeholder="Enter your full name" />
                            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtContactName" ErrorMessage="Full name is required." CssClass="profile-error-text" Display="Dynamic" ValidationGroup="ContactGroup" />
                        </div>

                        <!-- Email -->
                        <div class="contact-form-group">
                            <label class="contact-label" for="<%= txtContactEmail.ClientID %>">Email Address (ઈમેલ) *</label>
                            <asp:TextBox ID="txtContactEmail" runat="server" CssClass="contact-input" TextMode="Email" placeholder="yourname@example.com" />
                            <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtContactEmail" ErrorMessage="Email is required." CssClass="profile-error-text" Display="Dynamic" ValidationGroup="ContactGroup" />
                            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtContactEmail" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Enter a valid email address." CssClass="profile-error-text" Display="Dynamic" ValidationGroup="ContactGroup" />
                        </div>

                        <!-- District -->
                        <div class="contact-form-group">
                            <label class="contact-label" for="<%= ddlDistrict.ClientID %>">Select District (જિલ્લો) *</label>
                            <asp:DropDownList ID="ddlDistrict" runat="server" CssClass="contact-select">
                                <asp:ListItem Value="Gandhinagar" Text="Gandhinagar (ગાંધીનગર - State Capital)" Selected="True" />
                                <asp:ListItem Value="Ahmedabad" Text="Ahmedabad (અમદાવાદ)" />
                                <asp:ListItem Value="Rajkot" Text="Rajkot (રાજકોટ)" />
                                <asp:ListItem Value="Surat" Text="Surat (સુરત)" />
                                <asp:ListItem Value="Vadodara" Text="Vadodara (વડોદરા)" />
                                <asp:ListItem Value="Mehsana" Text="Mehsana (મહેસાણા)" />
                                <asp:ListItem Value="Bhavnagar" Text="Bhavnagar (ભાવનગર)" />
                                <asp:ListItem Value="Junagadh" Text="Junagadh (જૂનાગઢ)" />
                                <asp:ListItem Value="Jamnagar" Text="Jamnagar (જામનગર)" />
                                <asp:ListItem Value="Anand" Text="Anand (આણંદ)" />
                                <asp:ListItem Value="Kutch" Text="Kutch (કચ્છ)" />
                                <asp:ListItem Value="Dahod" Text="Dahod (દાહોદ)" />
                                <asp:ListItem Value="Patan" Text="Patan (પાટણ)" />
                                <asp:ListItem Value="Banaskantha" Text="Banaskantha (બનાસકાંઠા)" />
                                <asp:ListItem Value="Sabarkantha" Text="Sabarkantha (સાબરકાંઠા)" />
                            </asp:DropDownList>
                        </div>

                        <!-- Department / Subject Area -->
                        <div class="contact-form-group">
                            <label class="contact-label" for="<%= ddlDepartment.ClientID %>">Department / Scheme Category *</label>
                            <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="contact-select">
                                <asp:ListItem Value="Agriculture" Text="Agriculture & PM-Kisan (ખેતીવાડી)" />
                                <asp:ListItem Value="Healthcare" Text="Health & Ayushman Bharat (આરોગ્ય)" />
                                <asp:ListItem Value="Housing" Text="Rural Housing & PMAY (આવાસ)" />
                                <asp:ListItem Value="Social Welfare" Text="Social Justice & Welfare (સમાજ કલ્યાણ)" />
                                <asp:ListItem Value="Revenue & Land" Text="Revenue & 7/12 Records (મહેસૂલ)" />
                                <asp:ListItem Value="General Civic" Text="General District Office Query" />
                            </asp:DropDownList>
                        </div>

                        <!-- Subject -->
                        <div class="contact-form-group contact-full-col">
                            <label class="contact-label" for="<%= txtSubject.ClientID %>">Subject (વિષય) *</label>
                            <asp:TextBox ID="txtSubject" runat="server" CssClass="contact-input" placeholder="e.g. Discrepancy in PM-Kisan payment or Ayushman Card approval" />
                            <asp:RequiredFieldValidator ID="rfvSubject" runat="server" ControlToValidate="txtSubject" ErrorMessage="Subject is required." CssClass="profile-error-text" Display="Dynamic" ValidationGroup="ContactGroup" />
                        </div>

                        <!-- Message -->
                        <div class="contact-form-group contact-full-col">
                            <label class="contact-label" for="<%= txtMessage.ClientID %>">Detailed Inquiry / Message (વિગતવાર સંદેશો) *</label>
                            <asp:TextBox ID="txtMessage" runat="server" CssClass="contact-textarea" TextMode="MultiLine" Rows="5" placeholder="Explain your issue, scheme name, application number, or inquiry..." />
                            <asp:RequiredFieldValidator ID="rfvMsg" runat="server" ControlToValidate="txtMessage" ErrorMessage="Message details are required." CssClass="profile-error-text" Display="Dynamic" ValidationGroup="ContactGroup" />
                        </div>
                    </div>

                    <div style="margin-top: 20px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 14px;">
                        <span style="font-size: 12.5px; color: #64748b;">
                            &#128274; Queries are saved securely into the <strong>ContactInquiries</strong> database table.
                        </span>
                        <asp:Button ID="btnSubmitInquiry" runat="server" Text="Submit Inquiry &rarr;" CssClass="contact-btn-submit" ValidationGroup="ContactGroup" OnClick="btnSubmitInquiry_Click" />
                    </div>

                </div>

            </div>

            <!-- RIGHT SIDEBAR: Office Directory Contacts -->
            <aside class="contact-sidebar">

                <div class="office-directory-box">
                    <h3>🏛️ State Secretariat (ગાંધીનગર સચિવાલય)</h3>
                    
                    <div class="office-info-item">
                        <div class="office-icon">📍</div>
                        <div class="office-text">
                            <h4>New Sachivalaya Complex</h4>
                            <p>Sector 10, Gandhinagar - 382010, Gujarat, India</p>
                        </div>
                    </div>

                    <div class="office-info-item">
                        <div class="office-icon">📞</div>
                        <div class="office-text">
                            <h4>Panchayat &amp; Rural Dept</h4>
                            <p><a href="tel:07923250501">079-23250501</a> (Panchayat Desk)</p>
                        </div>
                    </div>

                    <div class="office-info-item">
                        <div class="office-icon">⏰</div>
                        <div class="office-text">
                            <h4>Office Working Hours</h4>
                            <p>Monday - Friday: 10:30 AM to 6:10 PM<br />(Closed 2nd & 4th Saturdays & Public Holidays)</p>
                        </div>
                    </div>
                </div>

                <div class="office-directory-box">
                    <h3>📞 District Citizen Helplines</h3>

                    <div class="office-info-item">
                        <div class="office-icon">☎️</div>
                        <div class="office-text">
                            <h4>CM Citizen Grievance (SWAGAT)</h4>
                            <p><a href="tel:18002335500">1800-233-5500</a> (Toll-Free)</p>
                        </div>
                    </div>

                    <div class="office-info-item">
                        <div class="office-icon">🌾</div>
                        <div class="office-text">
                            <h4>Kisan Call Centre (Agriculture)</h4>
                            <p><a href="tel:18001801551">1800-180-1551</a> (All India)</p>
                        </div>
                    </div>

                    <div class="office-info-item">
                        <div class="office-icon">🏥</div>
                        <div class="office-text">
                            <h4>Ayushman PM-JAY Gujarat</h4>
                            <p><a href="tel:18002331022">1800-233-1022</a> / 14555</p>
                        </div>
                    </div>

                    <div class="office-info-item">
                        <div class="office-icon">🌐</div>
                        <div class="office-text">
                            <h4>Official Gujarat Portal</h4>
                            <p><a href="https://gujaratindia.gov.in" target="_blank" rel="noopener">gujaratindia.gov.in &rarr;</a></p>
                        </div>
                    </div>
                </div>

            </aside>

        </div>

    </div>
</div>

</asp:Content>
