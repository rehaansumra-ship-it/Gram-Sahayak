<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="gram_sahayak.Pages.Home" %>

<asp:Content ID="HomeHead"
    ContentPlaceHolderID="HeadContent"
    runat="server">

    <link href="../Content/Home.css" rel="stylesheet" />

</asp:Content>

<asp:Content ID="HomeContent"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <!-- HERO SECTION -->
    <section class="home-hero">
        <div class="hero-container">

            <div class="hero-content">

                <span class="hero-badge">
                    ✦ &nbsp; Natural Growth &nbsp; • &nbsp;
                    <asp:Literal ID="litHeroSchemeCount" runat="server" Text="11" /> Schemes Available
                </span>

                <h1>
                    Find Government<br />
                    Schemes You May Be<br />
                    Eligible For
                </h1>

                <p class="hero-gujarati">
                    હવે સરકારી યોજનાઓનો લાભ મેળવો સરળતાથી
                </p>

                <p class="hero-description">
                    Empowering rural communities. Enter minimal
                    details to find schemes for agriculture,
                    housing, healthcare, and livelihood support
                    in under 3 minutes.
                </p>

                <div class="hero-buttons">
                    <a href="Checkeligibility.aspx"
                       class="btn-primary">
                        Check My Eligibility
                        <span>›</span>
                    </a>

                    <a href="Schemes.aspx"
                       class="btn-outline">
                        View All Schemes
                    </a>
                </div>

            </div>

            <div class="hero-image">
                <img src="../image/gram sahayak home page image.jpeg"
                     alt="Illustration of a rural Indian farm" />
            </div>

        </div>
    </section>


    <!-- FEATURES SECTION -->
    <section class="features-section">

        <div class="section-heading">
            <span class="section-label">BENEFITS</span>
            <h2>Designed For Simplicity</h2>
        </div>

        <div class="features-grid">

            <article class="feature-card">
                <div class="feature-icon">♧</div>

                <h3>Easy Eligibility Check</h3>

                <p>
                    Answer simple questions in English or
                    Gujarati to find out which schemes fit you.
                </p>
            </article>

            <article class="feature-card">
                <div class="feature-icon">▥</div>

                <h3>Compare Schemes</h3>

                <p>
                    View benefits side-by-side to understand
                    which government schemes suit your needs.
                </p>
            </article>

            <article class="feature-card">
                <div class="feature-icon">♙</div>

                <h3>Step-by-Step Guidance</h3>

                <p>
                    Get an easy application roadmap explaining
                    the process, documents required and where
                    to apply.
                </p>
            </article>

        </div>
    </section>


    <!-- POPULAR SCHEMES SECTION -->
    <section class="schemes-section">

        <div class="schemes-heading">

            <div>
                <span class="section-label orange-label">
                    YOUR BENEFITS
                </span>

                <h2>Popular Government Schemes</h2>
            </div>

            <a href="Schemes.aspx" class="view-all-link">
                <asp:Literal ID="litTotalSchemesLabel" runat="server" Text="View All Schemes →" />
            </a>

        </div>

        <div class="schemes-grid">
            <asp:Repeater ID="rptPopularSchemes" runat="server">
                <ItemTemplate>
                    <article class="scheme-card">
                        <span class="scheme-tag"><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("Category"))) %></span>

                        <div class="scheme-top">
                            <h3><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("SchemeName"))) %></h3>

                            <span class="scheme-amount">
                                <%# HttpUtility.HtmlEncode(Convert.ToString(Eval("ShortBenefit"))) %>
                            </span>
                        </div>

                        <p>
                            <%# HttpUtility.HtmlEncode(Convert.ToString(Eval("Benefit"))) %>
                        </p>

                        <a href="Checkeligibility.aspx" class="scheme-link">
                            Check Eligibility →
                        </a>
                    </article>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </section>


    <!-- HOW IT WORKS SECTION -->
    <section class="how-section">

        <div class="section-heading">
            <span class="section-label">STEP BY STEP</span>
            <h2>How Gram Sahayak Works</h2>
        </div>

        <div class="steps-grid">

            <article class="step-card">

                <div class="step-top">
                    <span class="step-number">01</span>
                    <span class="step-arrow">→</span>
                </div>

                <h3>Fill Basic Details</h3>

                <p>
                    Share your age, income, occupation,
                    family and basic eligibility information.
                </p>

            </article>

            <article class="step-card">

                <div class="step-top">
                    <span class="step-number">02</span>
                    <span class="step-arrow">→</span>
                </div>

                <h3>Get Matched Schemes</h3>

                <p>
                    Our eligibility checker matches your
                    details against the available scheme rules.
                </p>

            </article>

            <article class="step-card">

                <div class="step-top">
                    <span class="step-number">03</span>
                    <span class="step-arrow">→</span>
                </div>

                <h3>Apply with Guidance</h3>

                <p>
                    Discover the next steps, required documents
                    and official application resources.
                </p>

            </article>

        </div>

    </section>

</asp:Content>