<%@ Page Title="Forgot Password - Gram Sahayak" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="gram_sahayak.Pages.ForgotPassword" %>

<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Account.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-container">
        <div class="account-card">

            <!-- Green information panel -->
            <div class="account-info">
                <h1>Gram Sahayak</h1>
                <h2>Reset your account password</h2>
                <p>
                    Enter your registered email address to receive a 6-digit verification OTP.
                    An active registered email is required to recover your password safely.
                </p>
            </div>

            <!-- Forgot Password Form -->
            <div class="account-form">
                <h2>Forgot Password</h2>
                <p class="subtitle">Verify your registered email with an OTP to set a new password</p>

                <div class="step-indicator">
                    <span id="stepPill1" runat="server" class="step-pill active">1. Email</span>
                    <span id="stepPill2" runat="server" class="step-pill">2. Verify OTP</span>
                    <span id="stepPill3" runat="server" class="step-pill">3. New Password</span>
                </div>

                <!-- Feedback / Status Message -->
                <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />
                <asp:Label ID="lblDevNotice" runat="server" EnableViewState="false" />

                <!-- STEP 1: Enter Registered Email -->
                <asp:Panel ID="pnlStepEmail" runat="server" Visible="true">
                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtEmail"
                            Text="Registered Email Address *" />

                        <asp:TextBox ID="txtEmail" runat="server"
                            CssClass="form-control"
                            TextMode="Email"
                            placeholder="Enter your registered email address" />

                        <span class="field-hint">
                            A 6-digit OTP will be sent to this email address. Mobile or Aadhaar cannot be used here.
                        </span>

                        <asp:RequiredFieldValidator
                            ID="EmailRequired" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Registered email address is required."
                            CssClass="error-message"
                            ValidationGroup="StepEmail"
                            Display="Dynamic" />

                        <asp:RegularExpressionValidator
                            ID="EmailFormat" runat="server"
                            ControlToValidate="txtEmail"
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                            ErrorMessage="Enter a valid email address."
                            CssClass="error-message"
                            ValidationGroup="StepEmail"
                            Display="Dynamic" />
                    </div>

                    <asp:Button ID="btnSendOtp" runat="server"
                        Text="Send OTP to Email"
                        CssClass="account-button"
                        ValidationGroup="StepEmail"
                        OnClick="btnSendOtp_Click" />
                </asp:Panel>

                <!-- STEP 2: Verify Email OTP -->
                <asp:Panel ID="pnlStepOtp" runat="server" Visible="false">
                    <p class="field-hint" style="margin-top: 0; margin-bottom: 14px;">
                        OTP sent to: <strong><asp:Literal ID="litTargetEmail" runat="server" /></strong>
                    </p>

                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtOtp"
                            Text="6-Digit Email OTP *" />

                        <asp:TextBox ID="txtOtp" runat="server"
                            CssClass="form-control"
                            MaxLength="6"
                            placeholder="Enter 6-digit OTP from your email" />

                        <asp:RequiredFieldValidator
                            ID="OtpRequired" runat="server"
                            ControlToValidate="txtOtp"
                            ErrorMessage="OTP is required."
                            CssClass="error-message"
                            ValidationGroup="StepOtp"
                            Display="Dynamic" />

                        <asp:RegularExpressionValidator
                            ID="OtpFormat" runat="server"
                            ControlToValidate="txtOtp"
                            ValidationExpression="^\d{6}$"
                            ErrorMessage="OTP must be a 6-digit number."
                            CssClass="error-message"
                            ValidationGroup="StepOtp"
                            Display="Dynamic" />
                    </div>

                    <asp:Button ID="btnVerifyOtp" runat="server"
                        Text="Verify OTP"
                        CssClass="account-button"
                        ValidationGroup="StepOtp"
                        OnClick="btnVerifyOtp_Click" />

                    <div class="secondary-actions">
                        <asp:LinkButton ID="btnResendOtp" runat="server"
                            CssClass="secondary-link-btn"
                            CausesValidation="false"
                            OnClick="btnResendOtp_Click">Resend OTP</asp:LinkButton>

                        <asp:LinkButton ID="btnChangeEmail" runat="server"
                            CssClass="secondary-link-btn"
                            CausesValidation="false"
                            OnClick="btnChangeEmail_Click">Use another email</asp:LinkButton>
                    </div>
                </asp:Panel>

                <!-- STEP 3: Set New Password -->
                <asp:Panel ID="pnlStepReset" runat="server" Visible="false">
                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtNewPassword"
                            Text="New Password *" />

                        <asp:TextBox ID="txtNewPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="At least 8 characters with letter &amp; number" />

                        <asp:RequiredFieldValidator
                            ID="NewPasswordRequired" runat="server"
                            ControlToValidate="txtNewPassword"
                            ErrorMessage="New password is required."
                            CssClass="error-message"
                            ValidationGroup="StepReset"
                            Display="Dynamic" />

                        <asp:RegularExpressionValidator
                            ID="NewPasswordFormat" runat="server"
                            ControlToValidate="txtNewPassword"
                            ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                            ErrorMessage="Password must be at least 8 characters and contain a letter and a number."
                            CssClass="error-message"
                            ValidationGroup="StepReset"
                            Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <asp:Label runat="server" AssociatedControlID="txtConfirmPassword"
                            Text="Confirm New Password *" />

                        <asp:TextBox ID="txtConfirmPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Re-enter your new password" />

                        <asp:RequiredFieldValidator
                            ID="ConfirmPasswordRequired" runat="server"
                            ControlToValidate="txtConfirmPassword"
                            ErrorMessage="Please confirm your new password."
                            CssClass="error-message"
                            ValidationGroup="StepReset"
                            Display="Dynamic" />

                        <asp:CompareValidator
                            ID="PasswordCompare" runat="server"
                            ControlToValidate="txtConfirmPassword"
                            ControlToCompare="txtNewPassword"
                            ErrorMessage="Passwords do not match."
                            CssClass="error-message"
                            ValidationGroup="StepReset"
                            Display="Dynamic" />
                    </div>

                    <asp:Button ID="btnResetPassword" runat="server"
                        Text="Reset Password"
                        CssClass="account-button"
                        ValidationGroup="StepReset"
                        OnClick="btnResetPassword_Click" />

                    <div class="secondary-actions">
                        <asp:LinkButton ID="btnStartOver" runat="server"
                            CssClass="secondary-link-btn"
                            CausesValidation="false"
                            OnClick="btnStartOver_Click">Request a new OTP / Start over</asp:LinkButton>
                    </div>
                </asp:Panel>

                <p class="account-footer">
                    Remembered your password?
                    <a href="<%= ResolveUrl("~/Pages/Login.aspx") %>">Back to Sign In</a>
                </p>
            </div>

        </div>
    </div>

</asp:Content>
