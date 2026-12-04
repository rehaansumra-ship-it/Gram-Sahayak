using System;
using System.Web;
using System.Web.UI;
using gram_sahayak.Data;

namespace gram_sahayak.Pages
{
    public partial class Profile : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Protect page - unauthenticated visitors redirected to Login.aspx
            if (Session["UserId"] == null && (Session["IsLoggedIn"] == null || !(bool)Session["IsLoggedIn"]))
            {
                Response.Redirect("~/Pages/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadProfileData();
                LoadAvailableSchemesDropdown();
            }
        }

        private void LoadProfileData()
        {
            UserProfile profile = GetCurrentProfile();

            if (profile == null)
            {
                // If user record not found in DB, populate from session values
                litSidebarName.Text = Session["UserName"] as string ?? "Citizen";
                litSidebarEmail.Text = Session["UserEmail"] as string ?? "citizen@gujarat.gov.in";
                litSidebarUserId.Text = (Session["UserId"] ?? "1001").ToString();
                litAvatarInitials.Text = GetInitials(litSidebarName.Text);

                txtFullName.Text = Session["UserName"] as string ?? string.Empty;
                txtEmail.Text = Session["UserEmail"] as string ?? string.Empty;
                txtMobile.Text = Session["UserMobile"] as string ?? string.Empty;
                txtAadhaar.Text = Session["AadhaarNumber"] as string ?? string.Empty;

                UpdateAadhaarDisplay(txtAadhaar.Text.Trim());
                return;
            }

            // Populate form fields from database
            txtFullName.Text = profile.FullName;
            txtEmail.Text = profile.Email;
            txtMobile.Text = profile.Mobile;
            txtAadhaar.Text = profile.AadhaarNumber;

            SetDropdownValue(ddlGender, profile.Gender);
            txtDOB.Text = profile.DateOfBirth;
            SetDropdownValue(ddlCategory, profile.Category);
            SetDropdownValue(ddlOccupation, profile.Occupation);

            txtAddress.Text = profile.Address;
            SetDropdownValue(ddlDistrict, profile.District);
            txtTaluka.Text = profile.Taluka;
            txtPincode.Text = profile.Pincode;

            // Populate sidebar metadata
            litSidebarName.Text = Server.HtmlEncode(!string.IsNullOrEmpty(profile.FullName) ? profile.FullName : "Citizen");
            litSidebarEmail.Text = Server.HtmlEncode(!string.IsNullOrEmpty(profile.Email) ? profile.Email : "Not Provided");
            litSidebarUserId.Text = profile.UserId.ToString("D4");
            litSidebarDistrict.Text = Server.HtmlEncode(!string.IsNullOrEmpty(profile.District) ? profile.District : "Gujarat");
            litAvatarInitials.Text = Server.HtmlEncode(GetInitials(!string.IsNullOrEmpty(profile.FullName) ? profile.FullName : "Citizen"));

            UpdateAadhaarDisplay(profile.AadhaarNumber);
            LoadSavedSchemes(profile.UserId);
            LoadEligibilityHistory(profile.UserId);
        }

        private UserProfile GetCurrentProfile()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int userId))
            {
                var profile = DbHelper.GetUserById(userId);
                if (profile != null) return profile;
            }

            string email = Session["UserEmail"] as string;
            if (!string.IsNullOrEmpty(email))
            {
                var profile = DbHelper.GetUserByIdentifier(email);
                if (profile != null) return profile;
            }

            string mobile = Session["UserMobile"] as string;
            if (!string.IsNullOrEmpty(mobile))
            {
                var profile = DbHelper.GetUserByIdentifier(mobile);
                if (profile != null) return profile;
            }

            return null;
        }

        private void UpdateAadhaarDisplay(string aadhaar)
        {
            if (!string.IsNullOrWhiteSpace(aadhaar) && aadhaar.Length == 12)
            {
                pnlAadhaarLinked.Visible = true;
                pnlAadhaarNotLinked.Visible = false;
                litAadhaarDisplay.Text = $"XXXX-XXXX-{aadhaar.Substring(8)}";
            }
            else
            {
                pnlAadhaarLinked.Visible = false;
                pnlAadhaarNotLinked.Visible = true;
            }
        }

        private void SetDropdownValue(System.Web.UI.WebControls.DropDownList ddl, string value)
        {
            if (string.IsNullOrEmpty(value)) return;
            var item = ddl.Items.FindByValue(value);
            if (item != null)
            {
                ddl.ClearSelection();
                item.Selected = true;
            }
        }

        private string GetInitials(string name)
        {
            if (string.IsNullOrWhiteSpace(name)) return "GS";
            string[] parts = name.Trim().Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length >= 2)
            {
                return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
            }
            return parts[0].Length >= 2 ? parts[0].Substring(0, 2).ToUpper() : parts[0].ToUpper();
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            Page.Validate("ProfileGroup");
            if (!Page.IsValid)
            {
                return;
            }

            UserProfile existing = GetCurrentProfile();
            int currentUserId = existing != null ? existing.UserId : 0;
            if (currentUserId == 0 && Session["UserId"] != null)
            {
                int.TryParse(Session["UserId"].ToString(), out currentUserId);
            }

            var updatedProfile = new UserProfile
            {
                UserId = currentUserId,
                FullName = txtFullName.Text.Trim(),
                Email = txtEmail.Text.Trim().ToLowerInvariant(),
                Mobile = txtMobile.Text.Trim(),
                AadhaarNumber = txtAadhaar.Text.Trim(),
                Gender = ddlGender.SelectedValue,
                DateOfBirth = txtDOB.Text.Trim(),
                Category = ddlCategory.SelectedValue,
                Occupation = ddlOccupation.SelectedValue,
                Address = txtAddress.Text.Trim(),
                District = ddlDistrict.SelectedValue,
                Taluka = txtTaluka.Text.Trim(),
                Pincode = txtPincode.Text.Trim()
            };

            string error;
            bool success = DbHelper.UpdateUserProfile(updatedProfile, out error);

            if (success)
            {
                // Update active session values
                Session["UserName"] = updatedProfile.FullName;
                Session["UserEmail"] = updatedProfile.Email;
                Session["UserMobile"] = updatedProfile.Mobile;
                Session["AadhaarNumber"] = updatedProfile.AadhaarNumber;

                // Update UI state
                litSidebarName.Text = Server.HtmlEncode(updatedProfile.FullName);
                litSidebarEmail.Text = Server.HtmlEncode(updatedProfile.Email);
                litSidebarDistrict.Text = Server.HtmlEncode(!string.IsNullOrEmpty(updatedProfile.District) ? updatedProfile.District : "Gujarat");
                litAvatarInitials.Text = Server.HtmlEncode(GetInitials(updatedProfile.FullName));
                UpdateAadhaarDisplay(updatedProfile.AadhaarNumber);

                pnlProfileFeedback.Visible = true;
                pnlProfileFeedback.CssClass = "profile-feedback-box profile-feedback-success";
                litProfileFeedback.Text = "✔ <strong>Success:</strong> Your profile details and Aadhaar Card information have been updated in the portal. (તમારી પ્રોફાઇલ માહિતી સફળતાપૂર્વક સાચવવામાં આવી છે.)";
            }
            else
            {
                pnlProfileFeedback.Visible = true;
                pnlProfileFeedback.CssClass = "profile-feedback-box profile-feedback-error";
                litProfileFeedback.Text = "✖ <strong>Error:</strong> " + (!string.IsNullOrEmpty(error) ? Server.HtmlEncode(error) : "Failed to update profile. Please try again.");
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            // Secure logout: clear session and abandon
            Session.Clear();
            Session.Abandon();

            // Clear remember-me cookie if present
            if (Request.Cookies["GramSahayakUser"] != null)
            {
                HttpCookie c = new HttpCookie("GramSahayakUser")
                {
                    Expires = DateTime.Now.AddDays(-1)
                };
                Response.Cookies.Add(c);
            }

            // Redirect unauthenticated user to Login page
            Response.Redirect("~/Pages/Login.aspx");
        }

        private int GetCurrentUserId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int id))
            {
                return id;
            }
            var profile = GetCurrentProfile();
            return profile != null ? profile.UserId : 0;
        }

        private void LoadAvailableSchemesDropdown()
        {
            ddlAvailableSchemes.Items.Clear();
            var schemes = DbHelper.GetAllSchemes();
            if (schemes != null && schemes.Count > 0)
            {
                foreach (var s in schemes)
                {
                    ddlAvailableSchemes.Items.Add(new System.Web.UI.WebControls.ListItem(
                        $"{s.SchemeName} ({s.Category})", s.SchemeId.ToString()));
                }
            }
            else
            {
                ddlAvailableSchemes.Items.Add(new System.Web.UI.WebControls.ListItem("No schemes available in database", "0"));
            }
        }

        private void LoadSavedSchemes(int userId)
        {
            if (userId <= 0)
            {
                userId = GetCurrentUserId();
            }

            if (userId <= 0)
            {
                pnlNoSavedSchemes.Visible = true;
                rptSavedSchemes.Visible = false;
                return;
            }

            var saved = DbHelper.GetSavedSchemesForUser(userId);
            if (saved != null && saved.Count > 0)
            {
                pnlNoSavedSchemes.Visible = false;
                rptSavedSchemes.Visible = true;
                rptSavedSchemes.DataSource = saved;
                rptSavedSchemes.DataBind();
            }
            else
            {
                pnlNoSavedSchemes.Visible = true;
                rptSavedSchemes.Visible = false;
            }
        }

        private void LoadEligibilityHistory(int userId)
        {
            if (userId <= 0)
            {
                pnlNoEligibilityHistory.Visible = true;
                rptEligibilityHistory.Visible = false;
                return;
            }

            var history = DbHelper.GetEligibilityApplicationsForUser(userId);
            if (history != null && history.Count > 0)
            {
                pnlNoEligibilityHistory.Visible = false;
                rptEligibilityHistory.Visible = true;
                rptEligibilityHistory.DataSource = history;
                rptEligibilityHistory.DataBind();
            }
            else
            {
                pnlNoEligibilityHistory.Visible = true;
                rptEligibilityHistory.Visible = false;
            }
        }

        protected void btnQuickSaveScheme_Click(object sender, EventArgs e)
        {
            int userId = GetCurrentUserId();

            if (userId <= 0)
            {
                pnlSavedFeedback.Visible = true;
                pnlSavedFeedback.CssClass = "profile-feedback-box profile-feedback-error";
                litSavedFeedback.Text = "Cannot bookmark scheme: Active citizen account reference (UserId) not found.";
                return;
            }

            if (int.TryParse(ddlAvailableSchemes.SelectedValue, out int schemeId) && schemeId > 0)
            {
                string msg;
                bool ok = DbHelper.SaveSchemeForUser(userId, schemeId, out msg);
                pnlSavedFeedback.Visible = true;
                if (ok)
                {
                    pnlSavedFeedback.CssClass = "profile-feedback-box profile-feedback-success";
                    litSavedFeedback.Text = "✔ <strong>Success:</strong> " + Server.HtmlEncode(msg) + " (Linked via Foreign Key: SavedSchemes table)";
                }
                else
                {
                    pnlSavedFeedback.CssClass = "profile-feedback-box profile-feedback-error";
                    litSavedFeedback.Text = "ℹ <strong>Notice:</strong> " + Server.HtmlEncode(msg);
                }
                LoadSavedSchemes(userId);
            }
        }

        protected void rptSavedSchemes_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "RemoveScheme")
            {
                int userId = GetCurrentUserId();

                if (int.TryParse(e.CommandArgument.ToString(), out int schemeId) && userId > 0)
                {
                    bool deleted = DbHelper.RemoveSavedScheme(userId, schemeId);
                    pnlSavedFeedback.Visible = true;
                    if (deleted)
                    {
                        pnlSavedFeedback.CssClass = "profile-feedback-box profile-feedback-success";
                        litSavedFeedback.Text = "✔ Scheme bookmark removed successfully.";
                    }
                    else
                    {
                        pnlSavedFeedback.CssClass = "profile-feedback-box profile-feedback-error";
                        litSavedFeedback.Text = "Failed to remove scheme bookmark.";
                    }
                    LoadSavedSchemes(userId);
                }
            }
        }
    }
}
