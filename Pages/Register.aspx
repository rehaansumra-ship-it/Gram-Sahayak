<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="gram_sahayak.Pages.Register" %>



<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Account.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-container">
        <div class="account-card">

            <div class="account-info">
                <h1>Gram Sahayak</h1>
                <h2>Welcome to your village community</h2>
                <p>Create your account to explore government schemes
                   and check your eligibility.</p>
            </div>

            <div class="account-form">
                <h2>Create Account</h2>
                <p class="subtitle">Register to get started</p>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtName"
                        Text="Full Name" />

                    <asp:TextBox ID="txtName" runat="server"
                        CssClass="form-control"
                        placeholder="Enter your full name" />

                    <asp:RequiredFieldValidator
                        ID="NameRequired" runat="server"
                        ControlToValidate="txtName"
                        ErrorMessage="Full name is required."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtEmail"
                        Text="Email Address" />

                    <asp:TextBox ID="txtEmail" runat="server"
                        CssClass="form-control"
                        TextMode="Email"
                        placeholder="Enter your email" />

                    <span class="field-hint">
                        Required — password reset OTPs are sent to this email address.
                    </span>

                    <asp:RequiredFieldValidator
                        ID="EmailRequired" runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is required."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />

                    <asp:RegularExpressionValidator
                        ID="EmailFormat" runat="server"
                        ControlToValidate="txtEmail"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                        ErrorMessage="Enter a valid email address."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtMobile"
                        Text="Mobile Number" />

                    <asp:TextBox ID="txtMobile" runat="server"
                        CssClass="form-control"
                        MaxLength="10"
                        placeholder="10-digit mobile number" />

                    <asp:RequiredFieldValidator
                        ID="MobileRequired" runat="server"
                        ControlToValidate="txtMobile"
                        ErrorMessage="Mobile number is required."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />

                    <asp:RegularExpressionValidator
                        ID="MobileFormat" runat="server"
                        ControlToValidate="txtMobile"
                        ValidationExpression="^[6-9]\d{9}$"
                        ErrorMessage="Enter a valid 10-digit Indian mobile number."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtAadhaar"
                        Text="Aadhaar Card Number (આધાર કાર્ડ નંબર - વૈકલ્પિક/Optional)" />

                    <asp:TextBox ID="txtAadhaar" runat="server"
                        CssClass="form-control"
                        MaxLength="12"
                        placeholder="12-digit Aadhaar number (e.g. 123456789012)" />

                    <asp:RegularExpressionValidator
                        ID="AadhaarFormat" runat="server"
                        ControlToValidate="txtAadhaar"
                        ValidationExpression="^$|^\d{12}$"
                        ErrorMessage="Aadhaar number must be exactly 12 digits."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword"
                        Text="Password" />

                    <asp:TextBox ID="txtPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="At least 8 characters" />

                    <asp:RequiredFieldValidator
                        ID="PasswordRequired" runat="server"
                        ControlToValidate="txtPassword"
                        ErrorMessage="Password is required."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />

                    <asp:RegularExpressionValidator
                        ID="PasswordFormat" runat="server"
                        ControlToValidate="txtPassword"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                        ErrorMessage="Password must be at least 8 characters and contain a letter and a number."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtConfirmPassword"
                        Text="Confirm Password" />

                    <asp:TextBox ID="txtConfirmPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Re-enter your password" />

                    <asp:RequiredFieldValidator
                        ID="ConfirmRequired" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ErrorMessage="Please confirm your password."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />

                    <asp:CompareValidator
                        ID="PasswordCompare" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtPassword"
                        ErrorMessage="Passwords do not match."
                        CssClass="error-message"
                        ValidationGroup="Register"
                        Display="Dynamic" />
                </div>

                <asp:Label ID="lblMessage" runat="server" />

                <asp:Button ID="btnRegister" runat="server"
                    Text="Create Account"
                    CssClass="account-button"
                    ValidationGroup="Register"
                    OnClick="btnRegister_Click" />

                <p class="account-footer">
                    Already have an account?
                    <a href="<%= ResolveUrl("~/Pages/Login.aspx") %>">Login</a>
                </p>

            </div>
        </div>
    </div>

</asp:Content>
