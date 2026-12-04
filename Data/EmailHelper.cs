using System;
using System.Configuration;
using System.IO;
using System.Net;
using System.Net.Mail;
using System.Web;

namespace gram_sahayak.Data
{
    public static class EmailHelper
    {
        public static bool SendPasswordResetOtpEmail(
            string toEmail,
            string citizenName,
            string otpCode,
            out bool sentViaSmtp,
            out string infoOrErrorMessage)
        {
            sentViaSmtp = false;
            infoOrErrorMessage = string.Empty;

            if (string.IsNullOrWhiteSpace(toEmail) || string.IsNullOrWhiteSpace(otpCode))
            {
                infoOrErrorMessage = "Recipient email address and OTP are required.";
                return false;
            }

            string smtpHost = (ConfigurationManager.AppSettings["SmtpHost"] ?? "smtp.gmail.com").Trim();
            int smtpPort = 587;
            int.TryParse(ConfigurationManager.AppSettings["SmtpPort"], out smtpPort);
            if (smtpPort <= 0) smtpPort = 587;

            bool enableSsl = true;
            if (!bool.TryParse(ConfigurationManager.AppSettings["SmtpEnableSsl"], out enableSsl))
            {
                enableSsl = true;
            }

            string smtpUsername = (ConfigurationManager.AppSettings["SmtpUsername"] ?? string.Empty).Trim();
            string smtpPassword = ConfigurationManager.AppSettings["SmtpPassword"] ?? string.Empty;
            string fromEmail = (ConfigurationManager.AppSettings["SmtpFromEmail"] ?? string.Empty).Trim();
            string fromName = (ConfigurationManager.AppSettings["SmtpFromName"] ?? "Gram Sahayak Portal").Trim();

            if (string.IsNullOrWhiteSpace(fromEmail))
            {
                fromEmail = !string.IsNullOrWhiteSpace(smtpUsername)
                    ? smtpUsername
                    : "noreply@gramsahayak.local";
            }

            string safeName = HttpUtility.HtmlEncode(string.IsNullOrWhiteSpace(citizenName) ? "Citizen" : citizenName.Trim());
            string safeOtp = HttpUtility.HtmlEncode(otpCode.Trim());

            string subject = "Gram Sahayak - Password Reset OTP";
            string htmlBody = $@"
<!DOCTYPE html>
<html>
<body style=""margin:0;padding:0;background:#f5f8f4;font-family:Arial,sans-serif;color:#1f2937;"">
    <div style=""max-width:560px;margin:24px auto;background:#ffffff;border-radius:12px;overflow:hidden;border:1px solid #d5ddd6;"">
        <div style=""background:#176b45;color:#ffffff;padding:22px 28px;"">
            <h2 style=""margin:0;font-size:22px;"">Gram Sahayak Citizen Portal</h2>
            <p style=""margin:6px 0 0;font-size:13px;color:#d9f3e4;"">Password Reset Verification</p>
        </div>
        <div style=""padding:28px;"">
            <p style=""margin-top:0;font-size:15px;"">Namaste <strong>{safeName}</strong>,</p>
            <p style=""font-size:14px;line-height:1.6;"">
                We received a request to reset the password for your Gram Sahayak account.
                Use the One-Time Password (OTP) below to verify your email address:
            </p>
            <div style=""margin:22px 0;padding:16px;background:#f0f7f2;border:1px dashed #176b45;border-radius:8px;text-align:center;"">
                <div style=""font-size:12px;text-transform:uppercase;letter-spacing:1px;color:#4b5563;margin-bottom:6px;"">Your 6-Digit OTP</div>
                <div style=""font-size:30px;font-weight:700;letter-spacing:6px;color:#176b45;"">{safeOtp}</div>
            </div>
            <p style=""font-size:13px;color:#4b5563;line-height:1.6;"">
                This OTP is valid for <strong>10 minutes</strong>. Do not share this code with anyone.
                If you did not request a password reset, you can safely ignore this email.
            </p>
        </div>
    </div>
</body>
</html>";

            try
            {
                using (var message = new MailMessage())
                {
                    message.From = new MailAddress(fromEmail, fromName);
                    message.To.Add(new MailAddress(toEmail.Trim()));
                    message.Subject = subject;
                    message.Body = htmlBody;
                    message.IsBodyHtml = true;

                    bool hasSmtpCredentials =
                        !string.IsNullOrWhiteSpace(smtpHost) &&
                        !string.IsNullOrWhiteSpace(smtpUsername) &&
                        !string.IsNullOrWhiteSpace(smtpPassword);

                    using (var client = new SmtpClient())
                    {
                        if (hasSmtpCredentials)
                        {
                            client.Host = smtpHost;
                            client.Port = smtpPort;
                            client.EnableSsl = enableSsl;
                            client.DeliveryMethod = SmtpDeliveryMethod.Network;
                            client.UseDefaultCredentials = false;
                            client.Credentials = new NetworkCredential(smtpUsername, smtpPassword);
                            client.Timeout = 15000;
                            client.Send(message);

                            sentViaSmtp = true;
                            return true;
                        }
                        else
                        {
                            // Fallback for local testing before SMTP credentials are configured in Web.config
                            string pickupDir = HttpContext.Current != null
                                ? HttpContext.Current.Server.MapPath("~/App_Data/MailDrop")
                                : Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "MailDrop");

                            if (!Directory.Exists(pickupDir))
                            {
                                Directory.CreateDirectory(pickupDir);
                            }

                            client.DeliveryMethod = SmtpDeliveryMethod.SpecifiedPickupDirectory;
                            client.PickupDirectoryLocation = pickupDir;
                            client.Send(message);

                            sentViaSmtp = false;
                            infoOrErrorMessage = pickupDir;
                            return true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                sentViaSmtp = false;
                infoOrErrorMessage = "Failed to send OTP email: " + ex.Message;
                return false;
            }
        }
    }
}
