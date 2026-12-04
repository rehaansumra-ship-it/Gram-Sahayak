using System;
using System.Web;
using System.Web.Services;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Checkeligibility : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        [WebMethod(EnableSession = true)]
        public static object SaveEligibilityResult(
            int age,
            string gender,
            string stateName,
            string occupation,
            string incomeCategory,
            string casteCategory,
            int familySize,
            string houseType,
            string landHolding,
            string eligibleSchemes)
        {
            int? userId = null;
            string applicantName = "Citizen";

            if (HttpContext.Current != null && HttpContext.Current.Session != null)
            {
                if (HttpContext.Current.Session["UserId"] != null &&
                    int.TryParse(HttpContext.Current.Session["UserId"].ToString(), out int parsedId) &&
                    parsedId > 0)
                {
                    userId = parsedId;
                }

                if (HttpContext.Current.Session["UserName"] != null)
                {
                    applicantName = HttpContext.Current.Session["UserName"].ToString();
                }
            }

            int applicationId;
            string error;
            bool saved = DbHelper.SaveEligibilityApplication(
                userId,
                applicantName,
                gender,
                age,
                incomeCategory,
                casteCategory,
                landHolding,
                occupation,
                stateName,
                houseType,
                familySize,
                eligibleSchemes,
                out applicationId,
                out error);

            return new
            {
                success = saved,
                applicationId = applicationId,
                referenceCode = saved ? $"GS-ELIG-2026-{applicationId:D4}" : "",
                error = error
            };
        }
    }
}
