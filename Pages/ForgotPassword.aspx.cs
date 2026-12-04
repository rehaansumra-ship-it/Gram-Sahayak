using System;
using System.Web;
using System.Web.UI;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class ForgotPassword : System.Web.UI.Page
    {
        private const string SessionResetEmailKey = "ForgotPasswordEmail";
        private const string SessionResetOtpCodeKey = "ForgotPasswordOtpCode";
        private const string SessionResetVerifiedKey = "ForgotPasswordOtpVerified";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] != null || (Session["IsLoggedIn"] != null && (bool)Session["IsLoggedIn"]))
                {
                    Response.Redirect("~/Pages/Home.aspx");
                    return;
                }

                ClearResetSession();
                SetActiveStep(1);
            }
        }

        protected void btnSendOtp_Click(object sender, EventArgs e)
        {
            Page.Validate("StepEmail");
            if (!Page.IsValid)
            {
                SetActiveStep(1);
                return;
            }

            string email = txtEmail.Text.Trim().ToLowerInvariant();
            SendOtpToRegisteredEmail(email);
        }

        protected void btnResendOtp_Click(object sender, EventArgs e)
        {
            string email = Session[SessionResetEmailKey] as string;
            if (string.IsNullOrWhiteSpace(email))
            {
                ClearResetSession();
                SetActiveStep(1);
                ShowError("Session expired. Please enter your registered email address again.");
                return;
            }

            txtOtp.Text = string.Empty;
            SendOtpToRegisteredEmail(email);
        }

        protected void btnChangeEmail_Click(object sender, EventArgs e)
        {
            ClearResetSession();
            txtOtp.Text = string.Empty;
            SetActiveStep(1);
        }

        protected void btnStartOver_Click(object sender, EventArgs e)
        {
            ClearResetSession();
            txtOtp.Text = string.Empty;
            SetActiveStep(1);
        }

        protected void btnVerifyOtp_Click(object sender, EventArgs e)
        {
            Page.Validate("StepOtp");
            if (!Page.IsValid)
            {
                RestoreOtpTargetEmail();
                SetActiveStep(2);
                return;
            }

            string email = Session[SessionResetEmailKey] as string;
            if (string.IsNullOrWhiteSpace(email))
            {
                ClearResetSession();
                SetActiveStep(1);
                ShowError("Session expired. Please enter your registered email address again.");
                return;
            }

            string otp = txtOtp.Text.Trim();
            int userId;
            string error;

            if (DbHelper.VerifyPasswordResetOtp(email, otp, out userId, out error))
            {
                Session[SessionResetVerifiedKey] = true;
                Session[SessionResetOtpCodeKey] = otp;
                SetActiveStep(3);
                ShowSuccess("OTP verified! Please enter your new password below.");
            }
            else
            {
                Session[SessionResetVerifiedKey] = false;
                Session[SessionResetOtpCodeKey] = null;
                RestoreOtpTargetEmail();
                SetActiveStep(2);
                ShowError(error);
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            Page.Validate("StepReset");
            if (!Page.IsValid)
            {
                SetActiveStep(3);
                return;
            }

            string email = Session[SessionResetEmailKey] as string;
            string otp = Session[SessionResetOtpCodeKey] as string;
            bool isVerified = Session[SessionResetVerifiedKey] != null && (bool)Session[SessionResetVerifiedKey];

            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(otp) || !isVerified)
            {
                ClearResetSession();
                SetActiveStep(1);
                ShowError("Your verification session expired. Please verify your email OTP again.");
                return;
            }

            string newPassword = txtNewPassword.Text;
            string error;
            if (DbHelper.ResetUserPasswordWithOtp(email, otp, newPassword, out error))
            {
                ClearResetSession();
                Response.Redirect("~/Pages/Login.aspx?reset=success");
            }
            else
            {
                SetActiveStep(3);
                ShowError(!string.IsNullOrWhiteSpace(error) ? error : "Could not reset password. Please request a new OTP.");
            }
        }

        private void SendOtpToRegisteredEmail(string email)
        {
            UserProfile user = DbHelper.GetUserByEmail(email);
            if (user == null || string.IsNullOrWhiteSpace(user.Email))
            {
                ClearResetSession();
                SetActiveStep(1);
                ShowError("No account found with this email address. A registered email address is required to receive the OTP.");
                return;
            }

            string otpCode;
            string dbError;
            if (!DbHelper.CreatePasswordResetOtp(user.UserId, user.Email, out otpCode, out dbError))
            {
                SetActiveStep(1);
                ShowError(dbError);
                return;
            }

            bool sentViaSmtp;
            string mailInfo;
            if (!EmailHelper.SendPasswordResetOtpEmail(user.Email, user.FullName, otpCode, out sentViaSmtp, out mailInfo))
            {
                SetActiveStep(1);
                ShowError(mailInfo);
                return;
            }

            Session[SessionResetEmailKey] = user.Email;
            Session[SessionResetVerifiedKey] = false;
            Session[SessionResetOtpCodeKey] = null;

            litTargetEmail.Text = HttpUtility.HtmlEncode(MaskEmail(user.Email));
            SetActiveStep(2);

            if (sentViaSmtp)
            {
                ShowSuccess($"A 6-digit OTP has been sent to <strong>{HttpUtility.HtmlEncode(MaskEmail(user.Email))}</strong>. It is valid for 10 minutes.");
            }
            else
            {
                ShowSuccess($"OTP generated for <strong>{HttpUtility.HtmlEncode(MaskEmail(user.Email))}</strong> (valid for 10 minutes).");
                if (Request.IsLocal && HttpContext.Current.IsDebuggingEnabled)
                {
                    lblDevNotice.CssClass = "info-message";
                    lblDevNotice.Text =
                        "<strong>Local Dev Mode (SMTP not configured in Web.config):</strong> " +
                        "The email file was saved to <code>App_Data/MailDrop</code>. " +
                        $"Test OTP: <strong>{HttpUtility.HtmlEncode(otpCode)}</strong>. " +
                        "Add your <code>SmtpUsername</code> and <code>SmtpPassword</code> in <code>Web.config</code> to send real emails.";
                }
            }
        }

        private void RestoreOtpTargetEmail()
        {
            string email = Session[SessionResetEmailKey] as string;
            if (!string.IsNullOrWhiteSpace(email))
            {
                litTargetEmail.Text = HttpUtility.HtmlEncode(MaskEmail(email));
            }
        }

        private void SetActiveStep(int step)
        {
            pnlStepEmail.Visible = (step == 1);
            pnlStepOtp.Visible = (step == 2);
            pnlStepReset.Visible = (step == 3);

            stepPill1.Attributes["class"] = step == 1 ? "step-pill active" : "step-pill completed";
            stepPill2.Attributes["class"] = step == 2 ? "step-pill active" : (step > 2 ? "step-pill completed" : "step-pill");
            stepPill3.Attributes["class"] = step == 3 ? "step-pill active" : "step-pill";
        }

        private void ClearResetSession()
        {
            Session.Remove(SessionResetEmailKey);
            Session.Remove(SessionResetOtpCodeKey);
            Session.Remove(SessionResetVerifiedKey);
        }

        private void ShowError(string message)
        {
            lblMessage.CssClass = "error-message";
            lblMessage.Text = HttpUtility.HtmlEncode(message);
        }

        private void ShowSuccess(string htmlMessage)
        {
            lblMessage.CssClass = "success-message";
            lblMessage.Text = htmlMessage;
        }

        private static string MaskEmail(string email)
        {
            if (string.IsNullOrWhiteSpace(email)) return string.Empty;
            int atIndex = email.IndexOf('@');
            if (atIndex <= 1) return email;

            string local = email.Substring(0, atIndex);
            string domain = email.Substring(atIndex);
            if (local.Length <= 2)
            {
                return local[0] + "*" + domain;
            }
            return local.Substring(0, 2) + new string('*', Math.Min(local.Length - 2, 5)) + domain;
        }
    }
}
