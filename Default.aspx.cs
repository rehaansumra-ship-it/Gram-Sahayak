using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace gram_sahayak
{
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] != null || (Session["IsLoggedIn"] != null && (bool)Session["IsLoggedIn"]))
            {
                Response.Redirect("~/Pages/Home.aspx");
            }
            else
            {
                Response.Redirect("~/Pages/Login.aspx");
            }
        }
    }
}