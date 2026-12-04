using System;
using System.Web;
using System.Web.Services;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Help : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod(EnableSession = true)]
        public static object SubmitFeedback(int rating, string comments)
        {
            int? userId = null;
            if (HttpContext.Current != null && HttpContext.Current.Session != null && HttpContext.Current.Session["UserId"] != null)
            {
                if (int.TryParse(HttpContext.Current.Session["UserId"].ToString(), out int parsed))
                {
                    userId = parsed;
                }
            }

            int feedbackId;
            string error;
            bool success = DbHelper.SaveFeedback(userId, rating, comments, out feedbackId, out error);

            return new
            {
                success = success,
                feedbackId = feedbackId,
                error = error
            };
        }
    }
}