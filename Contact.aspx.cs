using System;
using System.Web.UI;
using gram_sahayak.Data;

namespace gram_sahayak
{
    public partial class Contact : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Auto-fill logged in citizen's info
                if (Session["UserName"] != null)
                {
                    txtContactName.Text = Session["UserName"].ToString();
                }

                if (Session["UserEmail"] != null)
                {
                    txtContactEmail.Text = Session["UserEmail"].ToString();
                }

                // If redirected from Help page with a specific district
                string districtParam = Request.QueryString["district"];
                if (!string.IsNullOrWhiteSpace(districtParam))
                {
                    var item = ddlDistrict.Items.FindByValue(districtParam.Trim());
                    if (item != null)
                    {
                        ddlDistrict.ClearSelection();
                        item.Selected = true;
                    }
                    else
                    {
                        // Match partial
                        foreach (System.Web.UI.WebControls.ListItem li in ddlDistrict.Items)
                        {
                            if (li.Value.Equals(districtParam.Trim(), StringComparison.OrdinalIgnoreCase))
                            {
                                ddlDistrict.ClearSelection();
                                li.Selected = true;
                                break;
                            }
                        }
                    }

                    txtSubject.Text = $"Inquiry for {districtParam} District Office / Taluka Desk";
                }
            }
        }

        protected void btnSubmitInquiry_Click(object sender, EventArgs e)
        {
            Page.Validate("ContactGroup");
            if (!Page.IsValid)
            {
                return;
            }

            string name = txtContactName.Text.Trim();
            string email = txtContactEmail.Text.Trim();
            string district = ddlDistrict.SelectedValue;
            string department = ddlDepartment.SelectedValue;
            string subject = $"[{district} - {department}] " + txtSubject.Text.Trim();
            string message = txtMessage.Text.Trim();

            int? userId = null;
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int parsedId))
            {
                userId = parsedId;
            }

            int inquiryId;
            string error;
            bool saved = DbHelper.SaveContactInquiry(userId, name, email, subject, message, out inquiryId, out error);

            pnlInquiryFeedback.Visible = true;
            if (saved)
            {
                pnlInquiryFeedback.CssClass = "contact-feedback-box contact-feedback-success";
                litInquiryFeedback.Text = $@"
                    ✔ <strong>Inquiry Submitted Successfully!</strong><br />
                    Your request has been officially recorded in the portal with Reference ID: 
                    <strong style='font-size: 15px; color: #065f46;'>GS-INQ-2026-{inquiryId:D4}</strong>.<br />
                    The {Server.HtmlEncode(district)} District Administration and Panchayat desk will review your details.";

                // Reset message fields
                txtSubject.Text = string.Empty;
                txtMessage.Text = string.Empty;
            }
            else
            {
                pnlInquiryFeedback.CssClass = "contact-feedback-box contact-feedback-error";
                litInquiryFeedback.Text = "✖ <strong>Submission Failed:</strong> " + (!string.IsNullOrEmpty(error) ? Server.HtmlEncode(error) : "Could not save inquiry. Please try again.");
            }
        }
    }
}