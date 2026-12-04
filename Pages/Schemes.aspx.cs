using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Schemes : System.Web.UI.Page
    {
        private HashSet<int> _savedIds = new HashSet<int>();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadSchemesFromDatabase();
            }
        }

        private void LoadSchemesFromDatabase()
        {
            int userId = GetCurrentUserId();
            _savedIds = userId > 0 ? DbHelper.GetSavedSchemeIdsForUser(userId) : new HashSet<int>();

            var schemes = DbHelper.GetAllSchemes();
            var viewModels = schemes.Select(s => new
            {
                s.SchemeId,
                s.SchemeName,
                s.GujaratiName,
                s.Category,
                FilterCategory = NormalizeFilterCategory(s.Category),
                s.Benefit,
                s.EligibilityCriteria,
                s.Department,
                s.ApplicationLink,
                s.ShortBenefit,
                s.MaxIncomeLimit,
                StateScope = string.IsNullOrWhiteSpace(s.StateScope) ? "national" : s.StateScope.ToLowerInvariant(),
                SearchTokens = BuildSearchTokens(s),
                IsSaved = _savedIds.Contains(s.SchemeId)
            }).ToList();

            rptSchemes.DataSource = viewModels;
            rptSchemes.DataBind();
        }

        private static string NormalizeFilterCategory(string category)
        {
            string c = (category ?? string.Empty).Trim().ToLowerInvariant();
            if (c.Contains("agri") || c.Contains("farm")) return "agriculture";
            if (c.Contains("health") || c.Contains("medic")) return "healthcare";
            if (c.Contains("hous") || c.Contains("awas")) return "housing";
            if (c.Contains("women") || c.Contains("girl")) return "women";
            if (c.Contains("edu") || c.Contains("scholar")) return "education";
            if (c.Contains("senior") || c.Contains("elder")) return "senior";
            if (c.Contains("pension") || c.Contains("shram")) return "pension";
            return c;
        }

        private static string BuildSearchTokens(SchemeItem s)
        {
            return string.Join(" ",
                s.SchemeName ?? "",
                s.GujaratiName ?? "",
                s.Category ?? "",
                s.Benefit ?? "",
                s.EligibilityCriteria ?? "",
                s.Department ?? "",
                s.ShortBenefit ?? "").ToLowerInvariant();
        }

        private int GetCurrentUserId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int id))
            {
                return id;
            }
            return 0;
        }

        [WebMethod(EnableSession = true)]
        public static object ToggleSaveScheme(int schemeId)
        {
            if (HttpContext.Current == null || HttpContext.Current.Session == null ||
                HttpContext.Current.Session["UserId"] == null ||
                !int.TryParse(HttpContext.Current.Session["UserId"].ToString(), out int userId) || userId <= 0)
            {
                return new { success = false, saved = false, message = "Please sign in to save schemes." };
            }

            var savedIds = DbHelper.GetSavedSchemeIdsForUser(userId);
            if (savedIds.Contains(schemeId))
            {
                bool removed = DbHelper.RemoveSavedScheme(userId, schemeId);
                return new
                {
                    success = removed,
                    saved = !removed,
                    message = removed ? "Removed from saved schemes." : "Could not remove bookmark."
                };
            }
            else
            {
                string msg;
                bool added = DbHelper.SaveSchemeForUser(userId, schemeId, out msg);
                return new
                {
                    success = added,
                    saved = added,
                    message = msg
                };
            }
        }
    }
}
