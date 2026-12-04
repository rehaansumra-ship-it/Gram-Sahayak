using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // If user is already logged in, redirect to Home
                if (Session["UserId"] != null || (Session["IsLoggedIn"] != null && (bool)Session["IsLoggedIn"]))
                {
                    Response.Redirect("~/Pages/Home.aspx");
                    return;
                }

                // Check for persistent remember cookie
                HttpCookie authCookie = Request.Cookies["GramSahayakUser"];
                if (authCookie != null && !string.IsNullOrEmpty(authCookie.Value))
                {
                    txtUsername.Text = authCookie.Value;
                    chkRememberMe.Checked = true;
                }

                if (string.Equals(Request.QueryString["reset"], "success", StringComparison.OrdinalIgnoreCase))
                {
                    lblMessage.CssClass = "success-message";
                    lblMessage.Text = "Your password has been reset successfully. Please sign in with your new password.";
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            string identifier = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            UserProfile user;
            bool authenticated = DbHelper.ValidateUser(identifier, password, out user);

            if (authenticated && user != null)
            {
                Session["UserId"] = user.UserId;
                Session["UserName"] = user.FullName;
                Session["UserEmail"] = user.Email;
                Session["UserMobile"] = user.Mobile;
                Session["AadhaarNumber"] = user.AadhaarNumber;
                Session["IsLoggedIn"] = true;
                Session["UserRole"] = "Citizen";

                if (chkRememberMe.Checked)
                {
                    HttpCookie rememberCookie = new HttpCookie("GramSahayakUser", identifier)
                    {
                        Expires = DateTime.Now.AddDays(30),
                        HttpOnly = true
                    };
                    Response.Cookies.Add(rememberCookie);
                }
                else
                {
                    if (Request.Cookies["GramSahayakUser"] != null)
                    {
                        HttpCookie removeCookie = new HttpCookie("GramSahayakUser")
                        {
                            Expires = DateTime.Now.AddDays(-1)
                        };
                        Response.Cookies.Add(removeCookie);
                    }
                }

                Response.Redirect("~/Pages/Home.aspx");
            }
            else
            {
                lblMessage.CssClass = "error-message";
                lblMessage.Text = "Invalid email/mobile or password. Please verify your credentials or register a new account.";
            }
        }
    }
}
