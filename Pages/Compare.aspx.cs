using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using Newtonsoft.Json;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Compare : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadSchemesForComparison();
            }
        }

        private void LoadSchemesForComparison()
        {
            var schemes = DbHelper.GetAllSchemes();
            if (schemes == null || schemes.Count == 0)
            {
                litSchemesJson.Text = "{}";
                return;
            }

            var dict = new Dictionary<string, object>();
            var options = new List<Tuple<string, string>>();

            foreach (var s in schemes)
            {
                string key = "scheme_" + s.SchemeId;
                string incomeText = s.MaxIncomeLimit > 0
                    ? $"Up to ₹{s.MaxIncomeLimit:N0} / year (subject to scheme rules)"
                    : "Subject to applicable scheme criteria";

                string scopeText = string.Equals(s.StateScope, "gujarat", StringComparison.OrdinalIgnoreCase)
                    ? "Gujarat State Portal / District Office"
                    : "Official Central Portal / Authorised CSC";

                dict[key] = new
                {
                    name = s.SchemeName,
                    category = s.Category,
                    benefit = s.Benefit,
                    age = "As per official scheme eligibility norms",
                    income = incomeText,
                    target = string.IsNullOrWhiteSpace(s.EligibilityCriteria) ? "Eligible citizens under scheme rules" : s.EligibilityCriteria,
                    docs = "Aadhaar, Residence/Income Certificate & Bank Account",
                    mode = string.IsNullOrWhiteSpace(s.Department) ? scopeText : $"{s.Department} ({scopeText})",
                    url = string.IsNullOrWhiteSpace(s.ApplicationLink) ? "#" : s.ApplicationLink
                };

                options.Add(Tuple.Create(key, s.SchemeName));
            }

            litSchemesJson.Text = JsonConvert.SerializeObject(dict);
            litSelect1Options.Text = BuildOptionsHtml(options, 0);
            litSelect2Options.Text = BuildOptionsHtml(options, Math.Min(1, options.Count - 1));
            litSelect3Options.Text = BuildOptionsHtml(options, Math.Min(2, options.Count - 1));
        }

        private static string BuildOptionsHtml(List<Tuple<string, string>> options, int selectedIndex)
        {
            var sb = new StringBuilder();
            for (int i = 0; i < options.Count; i++)
            {
                string val = HttpUtility.HtmlAttributeEncode(options[i].Item1);
                string text = HttpUtility.HtmlEncode(options[i].Item2);
                string selected = i == selectedIndex ? " selected" : "";
                sb.AppendLine($"<option value=\"{val}\"{selected}>{text}</option>");
            }
            return sb.ToString();
        }
    }
}
