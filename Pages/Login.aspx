<%@ Page Title="Citizen & CSC Login - Gram Sahayak" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="gram_sahayak.Pages.Login" %>

<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Account.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-container">
        <div class="account-card">

            <!-- Green information panel (Identical styling to Register page) -->
            <div class="account-info">
                <h1>Gram Sahayak</h1>
                <h2>Welcome back to your portal</h2>
                <p>Sign in to explore government schemes, check your DBT sanction status, and manage your citizen profile.</p>
            </div>

            <!-- Login form (Identical layout and colors to Register page) -->
            <div class="account-form">
                <h2>Sign In</h2>
                <p class="subtitle">Enter your credentials to access your account</p>

                <!-- Feedback / Status Message -->
                <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

                <!-- Email or Mobile -->
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtUsername"
                        Text="Email Address or Mobile Number" />

                    <asp:TextBox ID="txtUsername" runat="server"
                        CssClass="form-control"
                        placeholder="Enter registered email or 10-digit mobile" />

                    <asp:RequiredFieldValidator
                        ID="UsernameRequired" runat="server"
                        ControlToValidate="txtUsername"
                        ErrorMessage="Email address or mobile number is required."
                        CssClass="error-message"
                        ValidationGroup="Login"
                        Display="Dynamic" />
                </div>

                <!-- Password -->
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword"
                        Text="Password" />

                    <asp:TextBox ID="txtPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Enter your password" />

                    <asp:RequiredFieldValidator
                        ID="PasswordRequired" runat="server"
                        ControlToValidate="txtPassword"
                        ErrorMessage="Password is required."
                        CssClass="error-message"
                        ValidationGroup="Login"
                        Display="Dynamic" />
                </div>

                <div class="form-group" style="display: flex; align-items: center; justify-content: space-between; margin-top: 5px; margin-bottom: 20px;">
                    <label style="display: inline-flex; align-items: center; gap: 8px; font-weight: normal; font-size: 13.5px; color: #4b5563; cursor: pointer; margin-bottom: 0;">
                        <asp:CheckBox ID="chkRememberMe" runat="server" />
                        Remember me on this device
                    </label>
                    <a href="<%= ResolveUrl("~/Pages/ForgotPassword.aspx") %>" class="forgot-link">Forgot Password?</a>
                </div>

                <asp:Button ID="btnLogin" runat="server"
                    Text="Sign In"
                    CssClass="account-button"
                    ValidationGroup="Login"
                    OnClick="btnLogin_Click" />

                <p class="account-footer">
                    Don't have an account?
                    <a href="<%= ResolveUrl("~/Pages/Register.aspx") %>">Register</a>
                </p>

            </div>
        </div>
    </div>

</asp:Content>
