using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Data.SqlClient;
using System.Security.Cryptography;

using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] != null || (Session["IsLoggedIn"] != null && (bool)Session["IsLoggedIn"]))
                {
                    Response.Redirect("~/Pages/Home.aspx");
                }
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            string fullName = txtName.Text.Trim();
            string email = txtEmail.Text.Trim().ToLowerInvariant();
            string mobile = txtMobile.Text.Trim();
            string aadhaar = txtAadhaar.Text.Trim();
            string password = txtPassword.Text;

            int newUserId;
            string error;
            bool success = DbHelper.RegisterUser(fullName, email, mobile, password, aadhaar, out newUserId, out error);

            if (success)
            {
                Session["UserId"] = newUserId;
                Session["UserName"] = fullName;
                Session["UserEmail"] = email;
                Session["UserMobile"] = mobile;
                Session["AadhaarNumber"] = aadhaar;
                Session["IsLoggedIn"] = true;

                Response.Redirect("~/Pages/Home.aspx");
            }
            else
            {
                lblMessage.CssClass = "error-message";
                lblMessage.Text = !string.IsNullOrEmpty(error) ? error : "Registration could not be completed. Please try again.";
            }
        }
    }
}
