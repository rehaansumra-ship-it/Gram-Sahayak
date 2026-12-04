using System;
using System.Linq;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Home : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var schemes = DbHelper.GetAllSchemes();
                rptPopularSchemes.DataSource = schemes.Take(4).ToList();
                rptPopularSchemes.DataBind();

                if (schemes.Count > 0)
                {
                    litHeroSchemeCount.Text = schemes.Count.ToString();
                    litTotalSchemesLabel.Text = $"View All {schemes.Count} Schemes →";
                }
            }
        }
    }
}
