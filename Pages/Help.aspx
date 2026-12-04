<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Help.aspx.cs" Inherits="gram_sahayak.Pages.Help" %>


<asp:Content ID="HelpHead" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Help.css" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="HelpContent" ContentPlaceHolderID="MainContent" runat="server">

<section class="help-page">

    <div class="help-heading">
        <span class="help-label">OFFLINE ASSISTANCE</span>
        <h1>Get Help &amp; Support</h1>
        <p>Connect with local offices, Gram Panchayat administrators, and Service Centers near you.</p>
    </div>

    <div class="help-office-grid">

        <article class="help-office-card">
            <div class="help-office-icon green-icon">&#9638;</div>
            <span class="help-office-type">OFFLINE DESK</span>
            <h2>Gram Panchayat Office</h2>
            <p>Visit your local Gram Panchayat for direct physical support, document verification assistance, and offline registrations.</p>
            <div class="help-office-details">
                <p>&#128205; Nearest Local Panchayat Representative</p>
                <p>&#128222; Village Panchayat Office / Civic Desk</p>
            </div>
            <a class="help-card-button green-button"
               href="https://www.google.com/maps/search/Gram+Panchayat+office+near+me"
               target="_blank" rel="noopener">Get Directions</a>
        </article>

        <article class="help-office-card">
            <div class="help-office-icon orange-icon">&#9786;</div>
            <span class="help-office-type orange-text">DIGITAL FACILITATION</span>
            <h2>Common Service Centre (CSC)</h2>
            <p>CSC digital facilitators can assist you in application certification, uploads and technical, and complete online forms for you.</p>
            <div class="help-office-details">
                <p>&#128338; Hours: Mon - Sat, 9:00 AM - 6:00 PM</p>
                <p>&#10003; Services: Digital applications and government guidelines</p>
            </div>
            <a class="help-card-button orange-button"
               href="https://www.google.com/maps/search/Common+Service+Centre+CSC+near+me"
               target="_blank" rel="noopener">Find Nearest CSC</a>
        </article>

        <article class="help-office-card">
            <div class="help-office-icon blue-icon">&#127970;</div>
            <span class="help-office-type blue-text">OFFICIAL INQUIRY</span>
            <h2>District Government Office</h2>
            <p>For complex queries, eligibility escalations, or scheme complaints, contact the district authorities directly.</p>
            <div class="help-office-details">
                <p>&#128205; Jilla Seva Sadan / District Collectorate</p>
                <p>&#128222; Helpline: 1800-233-5500 (Citizen Desk)</p>
            </div>
            <a class="help-card-button outline-button" id="btnContactOffice"
               href="<%= ResolveUrl("~/Contact.aspx") %>">Contact Office &rarr;</a>
            <button type="button" class="help-card-button" id="btnScrollToDistrictFinder"
               style="margin-top: 8px; background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; cursor: pointer; font-size: 11px;">
               🔍 Locate District Office &amp; Portal
            </button>
        </article>

    </div>

    <!-- QUICK DISTRICT OFFICE LOCATOR & REDIRECT TOOL -->
    <div id="districtLocatorPanel" class="district-locator-panel" style="margin-top: 24px; background: #ffffff; border: 1px solid #bfdbfe; border-radius: 12px; padding: 24px; box-shadow: 0 4px 16px rgba(37, 99, 235, 0.08);">
        <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 16px; border-bottom: 1px solid #e2e8f0; padding-bottom: 12px;">
            <div>
                <span style="font-size: 11px; font-weight: 700; color: #1d4ed8; background: #eff6ff; padding: 3px 10px; border-radius: 9999px; text-transform: uppercase;">
                    Gujarat District Administration Directory
                </span>
                <h2 style="margin: 6px 0 0; font-size: 18px; color: #0f172a; font-weight: 700;">
                    🏛️ Contact Your District Collectorate &amp; Taluka Office (જિલ્લા કચેરી સંપર્ક)
                </h2>
            </div>
            <div style="font-size: 12.5px; color: #64748b;">
                Select your district to see official contacts, NIC portals, and direct grievance submission.
            </div>
        </div>

        <div style="display: flex; gap: 14px; flex-wrap: wrap; align-items: center; margin-bottom: 20px;">
            <label for="selGujaratDistrict" style="font-weight: 600; font-size: 13px; color: #334155;">
                Select District (જિલ્લો પસંદ કરો):
            </label>
            <select id="selGujaratDistrict" style="padding: 10px 14px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13.5px; color: #0f172a; min-width: 260px; background: #ffffff; cursor: pointer;">
                <option value="Gandhinagar" selected>Gandhinagar (ગાંધીનગર - Capital)</option>
                <option value="Ahmedabad">Ahmedabad (અમદાવાદ)</option>
                <option value="Surat">Surat (સુરત)</option>
                <option value="Rajkot">Rajkot (રાજકોટ)</option>
                <option value="Vadodara">Vadodara (વડોદરા)</option>
                <option value="Mehsana">Mehsana (મહેસાણા)</option>
                <option value="Junagadh">Junagadh (જૂનાગઢ)</option>
                <option value="Bhavnagar">Bhavnagar (ભાવનગર)</option>
                <option value="Jamnagar">Jamnagar (જામનગર)</option>
                <option value="Anand">Anand (આણંદ)</option>
                <option value="Kutch">Kutch (કચ્છ)</option>
                <option value="Dahod">Dahod (દાહોદ)</option>
                <option value="Patan">Patan (પાટણ)</option>
                <option value="Banaskantha">Banaskantha (બનાસકાંઠા)</option>
                <option value="Sabarkantha">Sabarkantha (સાબરકાંઠા)</option>
            </select>
        </div>

        <!-- Dynamic District Details Card -->
        <div id="districtInfoCard" style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 20px;">
            <!-- Rendered by JavaScript below -->
        </div>
    </div>

    <div class="help-helpline">
        <div class="helpline-icon">&#9742;</div>
        <div class="helpline-text">
            <h2>National Scheme Helpline: 1800-425-1033</h2>
            <p>Support availability and scheme-specific contact details should be verified with the official department.</p>
        </div>
        <a href="tel:18004251033" class="helpline-call">Call Now &#8594;</a>
    </div>

    <div class="help-main-grid">

        <div class="help-left-column">

            <section class="help-panel">
                <h2>How to Get Help Properly</h2>

                <div class="help-step">
                    <span class="help-step-number">01</span>
                    <div>
                        <h3>Identify your query or scheme matching discrepancy</h3>
                        <p>Verify your stated details and basic requirements.</p>
                    </div>
                </div>

                <div class="help-step">
                    <span class="help-step-number">02</span>
                    <div>
                        <h3>Choose the correct support facility</h3>
                        <p>Choose Panchayat for rural services, CSC for digital filings, District Office for escalations.</p>
                    </div>
                </div>

                <div class="help-step">
                    <span class="help-step-number">03</span>
                    <div>
                        <h3>Prepare &amp; carry required physical documentation</h3>
                        <p>Keep relevant identity, income, residence, and scheme documents ready.</p>
                    </div>
                </div>

                <div class="help-step">
                    <span class="help-step-number">04</span>
                    <div>
                        <h3>Visit during scheduled administrative hours</h3>
                        <p>Office timings differ; confirm them before visiting to avoid a second trip.</p>
                    </div>
                </div>
            </section>

            <section class="help-panel feedback-panel">
                <h2>Rate Your Experience</h2>
                <p>Help us improve Gram Sahayak. Share feedback regarding scheme access or system speed.</p>

                <div class="help-rating" role="group" aria-label="Rate your experience">
                    <button type="button" class="rating-star" data-rating="1" aria-label="1 star">&#9734;</button>
                    <button type="button" class="rating-star" data-rating="2" aria-label="2 stars">&#9734;</button>
                    <button type="button" class="rating-star" data-rating="3" aria-label="3 stars">&#9734;</button>
                    <button type="button" class="rating-star" data-rating="4" aria-label="4 stars">&#9734;</button>
                    <button type="button" class="rating-star" data-rating="5" aria-label="5 stars">&#9734;</button>
                    <span class="rating-message" id="ratingMessage">Rate your experience</span>
                </div>

                <asp:TextBox ID="ratingValue" runat="server" ClientIDMode="Static" style="display:none;" />
                <asp:RequiredFieldValidator ID="rfvRating" runat="server"
                    ControlToValidate="ratingValue"
                    ErrorMessage="Please select a star rating first."
                    CssClass="feedback-error"
                    Display="Dynamic"
                    ValidationGroup="FeedbackGroup" />
                <asp:RangeValidator ID="rvRating" runat="server"
                    ControlToValidate="ratingValue"
                    Type="Integer"
                    MinimumValue="1"
                    MaximumValue="5"
                    ErrorMessage="Please select a star rating between 1 and 5."
                    CssClass="feedback-error"
                    Display="Dynamic"
                    ValidationGroup="FeedbackGroup" />

                <label class="feedback-label" for="feedbackText">
                    Write your comments or suggestions (તમારો અભિપ્રાય લખો)
                </label>

                <asp:TextBox ID="feedbackText" runat="server" ClientIDMode="Static"
                    TextMode="MultiLine" Rows="4" MaxLength="1000"
                    placeholder="Write here..." />

                <asp:RequiredFieldValidator ID="rfvFeedback" runat="server"
                    ControlToValidate="feedbackText"
                    ErrorMessage="Please enter your feedback."
                    CssClass="feedback-error"
                    Display="Dynamic"
                    ValidationGroup="FeedbackGroup" />

                <p class="feedback-error" id="feedbackError" aria-live="polite"></p>

                <button type="button" class="feedback-submit" id="feedbackSubmit">
                    Submit Feedback
                </button>

                <div class="feedback-result" id="feedbackResult" role="status" hidden></div>
            </section>

        </div>

        <aside class="help-hotlines">
            <h2>National Civic Helplines</h2>
            <p class="hotline-intro">These contacts can help you find the right government service.</p>

            <div class="hotline-row">
                <span>Women Helpline (India)</span>
                <a href="tel:181">181</a>
            </div>

            <div class="hotline-row">
                <span>Child Helpline</span>
                <a href="tel:1098">1098</a>
            </div>

            <div class="hotline-row">
                <span>Senior Citizens Support Desk</span>
                <a href="tel:14567">14567</a>
            </div>

            <div class="hotline-row">
                <span>Disabled Persons' Civic Welfare Help</span>
                <a href="tel:1800114515">1800-11-4515</a>
            </div>

            <p class="hotline-note">
                Please verify helpline availability and purpose with the relevant official government source before relying on a number.
            </p>
        </aside>

    </div>

</section>

<script>
(function () {
    "use strict";

    var selectedRating = 0;
    var ratingButtons = Array.prototype.slice.call(
        document.querySelectorAll(".rating-star")
    );

    var ratingMessage = document.getElementById("ratingMessage");
    var feedbackText = document.getElementById("feedbackText");
    var feedbackError = document.getElementById("feedbackError");
    var feedbackResult = document.getElementById("feedbackResult");
    var feedbackSubmit = document.getElementById("feedbackSubmit");

    var ratingLabels = {
        1: "Poor",
        2: "Fair",
        3: "Good",
        4: "Very Good",
        5: "Excellent"
    };

    function updateRating(rating) {
        selectedRating = rating;
        var ratingInput = document.getElementById("ratingValue");
        if (ratingInput) {
            ratingInput.value = rating > 0 ? String(rating) : "";
        }

        ratingButtons.forEach(function (button) {
            var active = Number(button.dataset.rating) <= rating;
            button.classList.toggle("selected", active);
            button.textContent = active ? "\u2605" : "\u2606";
            button.setAttribute("aria-pressed",
                String(Number(button.dataset.rating) === rating));
        });

        ratingMessage.textContent = rating > 0 ? ratingLabels[rating] : "Rate your experience";
        feedbackError.textContent = "";
    }

    ratingButtons.forEach(function (button) {
        button.addEventListener("click", function () {
            updateRating(Number(button.dataset.rating));
        });

        button.addEventListener("mouseenter", function () {
            var hoverRating = Number(button.dataset.rating);

            ratingButtons.forEach(function (star) {
                star.classList.toggle(
                    "hovered",
                    Number(star.dataset.rating) <= hoverRating
                );
            });
        });
    });

    document.querySelector(".help-rating").addEventListener("mouseleave", function () {
        ratingButtons.forEach(function (star) {
            star.classList.remove("hovered");
        });
    });

    feedbackSubmit.addEventListener("click", function () {
        if (typeof (Page_ClientValidate) === "function") {
            Page_ClientValidate("FeedbackGroup");
            if (typeof (Page_IsValid) !== "undefined" && !Page_IsValid) {
                return;
            }
        }

        var comment = feedbackText.value.trim();
        feedbackError.textContent = "";
        feedbackSubmit.disabled = true;
        feedbackSubmit.textContent = "Saving to Database...";

        fetch("<%= ResolveUrl("~/Pages/Help.aspx/SubmitFeedback") %>", {
            method: "POST",
            headers: {
                "Content-Type": "application/json; charset=utf-8"
            },
            body: JSON.stringify({
                rating: selectedRating,
                comments: comment
            })
        })
        .then(function (response) {
            return response.json();
        })
        .then(function (data) {
            feedbackSubmit.disabled = false;
            feedbackSubmit.textContent = "Submit Feedback";

            var result = data.d || data;
            if (result && result.success) {
                feedbackResult.hidden = false;
                feedbackResult.className = "feedback-result visible";
                feedbackResult.style.color = "#065f46";
                feedbackResult.style.background = "#ecfdf5";
                feedbackResult.style.border = "1px solid #a7f3d0";
                feedbackResult.style.padding = "12px 16px";
                feedbackResult.style.borderRadius = "8px";
                feedbackResult.style.marginTop = "14px";
                feedbackResult.innerHTML = 
                    "✔ <strong>Feedback Saved!</strong> Thank you for your " + selectedRating +
                    "-star rating. Your response has been securely saved to the database (Reference ID: <strong>GS-FB-" + 
                    result.feedbackId + "</strong>).";

                feedbackText.value = "";
                updateRating(0);
            } else {
                feedbackError.textContent = result && result.error ? result.error : "Could not save feedback. Please try again.";
            }
        })
        .catch(function (err) {
            feedbackSubmit.disabled = false;
            feedbackSubmit.textContent = "Submit Feedback";
            feedbackError.textContent = "Network error: Unable to save feedback. Please try again.";
        });
    });

    // -------------------------------------------------------------
    // DISTRICT DIRECTORY & REDIRECT LOGIC
    // -------------------------------------------------------------
    var districtData = {
        Gandhinagar: {
            name: "Gandhinagar (ગાંધીનગર)",
            collectorate: "District Collector Office, Jilla Seva Sadan, Sector 11, Gandhinagar - 382011",
            tdo: "Taluka Panchayat Office, Sector 17, Gandhinagar",
            phone: "079-23259000 / 1800-233-5500",
            email: "collector-gan@gujarat.gov.in",
            portalUrl: "https://gandhinagar.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Gandhinagar"
        },
        Ahmedabad: {
            name: "Ahmedabad (અમદાવાદ)",
            collectorate: "District Collectorate, Near Subhash Bridge, Ashram Road, Ahmedabad - 380027",
            tdo: "District Panchayat Bhavan, Bhadra, Ahmedabad",
            phone: "079-27551681 / 079-27551682",
            email: "collector-ahd@gujarat.gov.in",
            portalUrl: "https://ahmedabad.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Ahmedabad"
        },
        Surat: {
            name: "Surat (સુરત)",
            collectorate: "Jilla Seva Sadan-1, Athwalines, Surat - 395001",
            tdo: "Taluka Panchayat Bhavan, Ring Road, Surat",
            phone: "0261-2471121 / 0261-2472424",
            email: "collector-sur@gujarat.gov.in",
            portalUrl: "https://surat.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Surat"
        },
        Rajkot: {
            name: "Rajkot (રાજકોટ)",
            collectorate: "District Collectorate Office, Shroff Road, Rajkot - 360001",
            tdo: "District Panchayat, Jilla Panchayat Chowk, Rajkot",
            phone: "0281-2473900 / 0281-2473901",
            email: "collector-raj@gujarat.gov.in",
            portalUrl: "https://rajkot.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Rajkot"
        },
        Vadodara: {
            name: "Vadodara (વડોદરા)",
            collectorate: "Collector Office, Kothi Compound, Raopura, Vadodara - 390001",
            tdo: "Taluka Seva Sadan, Kothi Building, Vadodara",
            phone: "0265-2420000 / 0265-2432000",
            email: "collector-vad@gujarat.gov.in",
            portalUrl: "https://vadodara.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Vadodara"
        },
        Mehsana: {
            name: "Mehsana (મહેસાણા)",
            collectorate: "District Seva Sadan, Rajmahal Road, Mehsana - 384001",
            tdo: "Taluka Panchayat Office, Station Road, Mehsana",
            phone: "02762-222200 / 1800-233-5500",
            email: "collector-meh@gujarat.gov.in",
            portalUrl: "https://mehsana.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Mehsana"
        },
        Junagadh: {
            name: "Junagadh (જૂનાગઢ)",
            collectorate: "Jilla Seva Sadan, Sardar Baug, Junagadh - 362001",
            tdo: "Taluka Panchayat, College Road, Junagadh",
            phone: "0285-2630100",
            email: "collector-jun@gujarat.gov.in",
            portalUrl: "https://junagadh.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Junagadh"
        },
        Bhavnagar: {
            name: "Bhavnagar (ભાવનગર)",
            collectorate: "District Collector Office, Kalanala, Bhavnagar - 364001",
            tdo: "Taluka Seva Sadan, Court Road, Bhavnagar",
            phone: "0278-2424000",
            email: "collector-bha@gujarat.gov.in",
            portalUrl: "https://bhavnagar.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Bhavnagar"
        },
        Jamnagar: {
            name: "Jamnagar (જામનગર)",
            collectorate: "District Collectorate, Saru Section Road, Jamnagar - 361008",
            tdo: "District Panchayat Office, Lal Bungalow, Jamnagar",
            phone: "0288-2550100",
            email: "collector-jam@gujarat.gov.in",
            portalUrl: "https://jamnagar.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Jamnagar"
        },
        Anand: {
            name: "Anand (આણંદ)",
            collectorate: "District Seva Sadan, Borsad Chokdi, Anand - 388001",
            tdo: "Taluka Panchayat Office, Station Road, Anand",
            phone: "02692-260100",
            email: "collector-ana@gujarat.gov.in",
            portalUrl: "https://anand.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Anand"
        },
        Kutch: {
            name: "Kutch (કચ્છ - Bhuj)",
            collectorate: "District Collector Office, Mundra Road, Bhuj-Kutch - 370001",
            tdo: "Taluka Panchayat, Jubilee Ground, Bhuj",
            phone: "02832-250020",
            email: "collector-kut@gujarat.gov.in",
            portalUrl: "https://kutch.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Bhuj+Kutch"
        },
        Dahod: {
            name: "Dahod (દાહોદ)",
            collectorate: "District Seva Sadan, Govindnagar Road, Dahod - 389151",
            tdo: "Taluka Panchayat, Godhra Road, Dahod",
            phone: "02673-239100",
            email: "collector-dah@gujarat.gov.in",
            portalUrl: "https://dahod.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Dahod"
        },
        Patan: {
            name: "Patan (પાટણ)",
            collectorate: "District Seva Sadan, Highway Road, Patan - 384265",
            tdo: "Taluka Panchayat Bhavan, Patan",
            phone: "02766-224400",
            email: "collector-pat@gujarat.gov.in",
            portalUrl: "https://patan.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Patan"
        },
        Banaskantha: {
            name: "Banaskantha (બનાસકાંઠા - Palanpur)",
            collectorate: "District Seva Sadan-1, Joravar Palace, Palanpur - 385001",
            tdo: "Taluka Panchayat, Station Road, Palanpur",
            phone: "02742-252200",
            email: "collector-ban@gujarat.gov.in",
            portalUrl: "https://banaskantha.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Palanpur"
        },
        Sabarkantha: {
            name: "Sabarkantha (સાબરકાંઠા - Himatnagar)",
            collectorate: "District Seva Sadan, Mehsana-Himatnagar Highway, Himatnagar - 383001",
            tdo: "Taluka Panchayat Office, Himatnagar",
            phone: "02772-240100",
            email: "collector-sab@gujarat.gov.in",
            portalUrl: "https://sabarkantha.nic.in",
            mapsUrl: "https://www.google.com/maps/search/Collector+Office+Himatnagar"
        }
    };

    var selDistrict = document.getElementById("selGujaratDistrict");
    var districtInfoCard = document.getElementById("districtInfoCard");
    var contactOfficeBaseUrl = "<%= ResolveUrl("~/Contact.aspx") %>";

    function renderDistrictInfo(distKey) {
        var info = districtData[distKey] || districtData.Gandhinagar;
        districtInfoCard.innerHTML = `
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 18px;">
                <div>
                    <h3 style="margin: 0 0 6px; font-size: 15px; color: #1e3a8a; font-weight: 700;">
                        🏢 ${info.name} Collectorate Desk
                    </h3>
                    <p style="margin: 0 0 4px; font-size: 13px; color: #334155; line-height: 1.5;">
                        <strong>Address:</strong> ${info.collectorate}
                    </p>
                    <p style="margin: 0; font-size: 12.5px; color: #64748b;">
                        <strong>Taluka Desk:</strong> ${info.tdo}
                    </p>
                </div>
                <div>
                    <h3 style="margin: 0 0 6px; font-size: 14px; color: #047857; font-weight: 700;">
                        📞 Contact Channels
                    </h3>
                    <p style="margin: 0 0 4px; font-size: 13px; color: #334155;">
                        <strong>Phone:</strong> <a href="tel:${info.phone.split('/')[0].trim()}" style="color: #2563eb; text-decoration: none; font-weight: 600;">${info.phone}</a>
                    </p>
                    <p style="margin: 0; font-size: 13px; color: #334155;">
                        <strong>Official Email:</strong> <a href="mailto:${info.email}" style="color: #2563eb; text-decoration: none;">${info.email}</a>
                    </p>
                </div>
            </div>

            <!-- Action Redirect Buttons -->
            <div style="display: flex; gap: 10px; flex-wrap: wrap; padding-top: 14px; border-top: 1px solid #e2e8f0;">
                <a href="${contactOfficeBaseUrl}?district=${encodeURIComponent(distKey)}" 
                   style="display: inline-flex; align-items: center; gap: 6px; background-color: #2563eb; color: #ffffff; padding: 10px 18px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 700; transition: background 0.2s;">
                    ✉️ Contact Office &amp; Submit Inquiry &rarr;
                </a>
                <a href="${info.portalUrl}" target="_blank" rel="noopener noreferrer"
                   style="display: inline-flex; align-items: center; gap: 6px; background-color: #ffffff; color: #1e293b; border: 1px solid #cbd5e1; padding: 10px 16px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600;">
                    🌐 Official ${distKey} NIC Portal &#8599;
                </a>
                <a href="${info.mapsUrl}" target="_blank" rel="noopener noreferrer"
                   style="display: inline-flex; align-items: center; gap: 6px; background-color: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; padding: 10px 16px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600;">
                    📍 Google Maps Directions
                </a>
            </div>
        `;
    }

    if (selDistrict) {
        selDistrict.addEventListener("change", function () {
            renderDistrictInfo(this.value);
        });
        renderDistrictInfo(selDistrict.value);
    }

    var btnScroll = document.getElementById("btnScrollToDistrictFinder");
    if (btnScroll) {
        btnScroll.addEventListener("click", function () {
            var panel = document.getElementById("districtLocatorPanel");
            if (panel) {
                panel.scrollIntoView({ behavior: "smooth", block: "start" });
                if (selDistrict) selDistrict.focus();
            }
        });
    }
})();
</script>

</asp:Content>
