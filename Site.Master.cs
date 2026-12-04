using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace gram_sahayak
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            // Protect all pages except Register, Login, and ForgotPassword
            string currentPath = (Request.AppRelativeCurrentExecutionFilePath ?? string.Empty).ToLowerInvariant();

            bool isAuthPage = currentPath.Contains("register") ||
                              currentPath.Contains("login") ||
                              currentPath.Contains("forgotpassword");

            bool isLoggedIn = Session["UserId"] != null || 
                              (Session["IsLoggedIn"] != null && (bool)Session["IsLoggedIn"]);

            if (!isLoggedIn && !isAuthPage)
            {
                Response.Redirect("~/Pages/Login.aspx", true);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {

        }
    }
}