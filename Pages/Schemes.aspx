<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Schemes.aspx.cs" Inherits="gram_sahayak.Pages.Schemes" %>
<asp:Content ID="SchemesHead" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Schemes.css" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="SchemesContent" ContentPlaceHolderID="MainContent" runat="server">

<section class="schemes-page">
    <div class="schemes-container">

        <div class="schemes-heading">
            <span class="heading-label">GRAM SAHAYAK</span>
            <h1>All Government Schemes</h1>
            <p>બધી સરકારી યોજનાઓ — Find government benefits for you and your family.</p>
        </div>

        <div class="scheme-search">
            <span class="search-icon">⌕</span>
            <input type="search" id="schemeSearch"
                placeholder="Search schemes by name, keyword or benefit..." />
            <button type="button" id="searchButton">Search</button>
        </div>

        <div class="all-schemes-layout">

            <!-- LEFT FILTER SIDEBAR -->
            <aside class="scheme-filters">

                <div class="filter-heading">
                    <h2>Filters</h2>
                    <button type="button" id="clearFilters">Clear All</button>
                </div>

                <div class="filter-group">
                    <h3>Target Category</h3>

                    <label><input type="checkbox" class="category-filter" value="agriculture" /> Farmers &amp; Agriculture</label>
                    <label><input type="checkbox" class="category-filter" value="education" /> Students &amp; Education</label>
                    <label><input type="checkbox" class="category-filter" value="women" /> Women &amp; Girls</label>
                    <label><input type="checkbox" class="category-filter" value="senior" /> Senior Citizens</label>
                    <label><input type="checkbox" class="category-filter" value="healthcare" /> Healthcare &amp; Insurance</label>
                    <label><input type="checkbox" class="category-filter" value="pension" /> Pension &amp; Welfare</label>
                    <label><input type="checkbox" class="category-filter" value="housing" /> Housing Assistance</label>
                </div>

                <div class="filter-group">
                    <h3>Maximum Family Income</h3>
                    <div class="income-value">Up to ₹<span id="incomeDisplay">5,00,000</span> / year</div>

                    <input type="range" id="incomeRange" min="50000" max="1000000"
                        step="50000" value="500000" />

                    <div class="range-labels">
                        <span>₹50,000</span>
                        <span>₹10,00,000</span>
                    </div>
                </div>

                <div class="filter-group state-filter">
                    <h3>State Preference</h3>
                    <select id="statePreference">
                        <option value="all">All States</option>
                        <option value="gujarat" selected>Gujarat (ગુજરાત)</option>
                        <option value="national">Central Government</option>
                    </select>
                </div>

            </aside>

            <!-- SCHEME RESULTS -->
            <div class="scheme-results-area">

                <div class="results-heading">
                    <h2>Available Schemes</h2>
                    <span id="resultsCount">0 schemes found</span>
                </div>

                <div class="scheme-cards" id="schemeCards">
                    <asp:Repeater ID="rptSchemes" runat="server">
                        <ItemTemplate>
                            <article class="all-scheme-card"
                                data-category="<%# HttpUtility.HtmlAttributeEncode(Convert.ToString(Eval("FilterCategory"))) %>"
                                data-income="<%# Eval("MaxIncomeLimit") %>"
                                data-state="<%# HttpUtility.HtmlAttributeEncode(Convert.ToString(Eval("StateScope"))) %>"
                                data-search="<%# HttpUtility.HtmlAttributeEncode(Convert.ToString(Eval("SearchTokens"))) %>">

                                <div class="card-meta">
                                    <span class="scheme-badge"><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("Category"))) %></span>
                                    <strong><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("ShortBenefit"))) %></strong>
                                </div>

                                <h2><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("SchemeName"))) %></h2>
                                <div class="scheme-gujarati-sub"><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("GujaratiName"))) %></div>
                                <p><%# HttpUtility.HtmlEncode(Convert.ToString(Eval("Benefit"))) %></p>

                                <div class="scheme-card-actions">
                                    <a href="<%# HttpUtility.HtmlAttributeEncode(Convert.ToString(Eval("ApplicationLink"))) %>" target="_blank" rel="noopener noreferrer">Official Website ↗</a>
                                    <button type="button"
                                        class='btn-save-scheme <%# (bool)Eval("IsSaved") ? "saved" : "" %>'
                                        data-scheme-id='<%# Eval("SchemeId") %>'
                                        onclick="toggleSaveScheme(this)">
                                        <%# (bool)Eval("IsSaved") ? "✓ Saved" : "☆ Save Scheme" %>
                                    </button>
                                </div>
                            </article>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <div id="noSchemesFound" class="no-schemes" hidden>
                    <h3>No matching schemes found</h3>
                    <p>Try changing your search, income limit, state or category filters.</p>
                </div>

                <nav class="scheme-pagination" aria-label="Scheme pagination">
                    <button type="button" id="previousPage" disabled>Previous</button>
                    <div id="pageNumbers"></div>
                    <button type="button" id="nextPage">Next</button>
                </nav>

            </div>
        </div>

        <div class="schemes-note">
            <strong>Important:</strong> Scheme details, income limits and benefits can change. Check the official government website to confirm your eligibility.
        </div>

    </div>
</section>

<script>
(function () {
    const searchInput = document.getElementById("schemeSearch");
    const searchButton = document.getElementById("searchButton");
    const categoryInputs = Array.from(document.querySelectorAll(".category-filter"));
    const incomeRange = document.getElementById("incomeRange");
    const incomeDisplay = document.getElementById("incomeDisplay");
    const stateSelect = document.getElementById("statePreference");
    const clearButton = document.getElementById("clearFilters");
    const cards = Array.from(document.querySelectorAll(".all-scheme-card"));
    const noResults = document.getElementById("noSchemesFound");
    const previousButton = document.getElementById("previousPage");
    const nextButton = document.getElementById("nextPage");
    const pageNumbers = document.getElementById("pageNumbers");
    const resultsCount = document.getElementById("resultsCount");

    let currentPage = 1;
    const pageSize = 6;

    function getFilteredCards() {
        const query = searchInput.value.trim().toLowerCase();

        const selectedCategories = categoryInputs
            .filter(input => input.checked)
            .map(input => input.value);

        const maxIncome = Number(incomeRange.value);
        const selectedState = stateSelect.value;

        return cards.filter(card => {
            const categoryMatch =
                selectedCategories.length === 0 ||
                selectedCategories.includes(card.dataset.category);

            const incomeMatch =
                Number(card.dataset.income) <= maxIncome;

            const cardState = card.dataset.state;
            const stateMatch =
                selectedState === "all" ||
                cardState === "national" ||
                cardState === selectedState;

            const searchableText =
                (card.innerText + " " + card.dataset.search).toLowerCase();

            const searchMatch =
                !query || searchableText.includes(query);

            return categoryMatch && incomeMatch && stateMatch && searchMatch;
        });
    }

    function renderPageNumbers(totalPages) {
        pageNumbers.innerHTML = "";

        for (let page = 1; page <= totalPages; page++) {
            const button = document.createElement("button");
            button.type = "button";
            button.textContent = page;
            button.className = "page-number" +
                (page === currentPage ? " active" : "");

            button.addEventListener("click", function () {
                currentPage = page;
                renderSchemes();
            });

            pageNumbers.appendChild(button);
        }
    }

    function renderSchemes() {
        const filteredCards = getFilteredCards();
        const totalPages = Math.max(1, Math.ceil(filteredCards.length / pageSize));

        if (currentPage > totalPages) {
            currentPage = totalPages;
        }

        cards.forEach(card => {
            card.hidden = true;
        });

        const start = (currentPage - 1) * pageSize;
        filteredCards.slice(start, start + pageSize).forEach(card => {
            card.hidden = false;
        });

        noResults.hidden = filteredCards.length !== 0;

        resultsCount.textContent =
            filteredCards.length + (filteredCards.length === 1
                ? " scheme found"
                : " schemes found");

        previousButton.disabled = currentPage === 1;
        nextButton.disabled = currentPage >= totalPages;

        renderPageNumbers(totalPages);
    }

    searchButton.addEventListener("click", function () {
        currentPage = 1;
        renderSchemes();
    });

    searchInput.addEventListener("input", function () {
        currentPage = 1;
        renderSchemes();
    });

    searchInput.addEventListener("keydown", function (event) {
        if (event.key === "Enter") {
            event.preventDefault();
            currentPage = 1;
            renderSchemes();
        }
    });

    categoryInputs.forEach(input => {
        input.addEventListener("change", function () {
            currentPage = 1;
            renderSchemes();
        });
    });

    incomeRange.addEventListener("input", function () {
        incomeDisplay.textContent =
            Number(incomeRange.value).toLocaleString("en-IN");

        currentPage = 1;
        renderSchemes();
    });

    stateSelect.addEventListener("change", function () {
        currentPage = 1;
        renderSchemes();
    });

    clearButton.addEventListener("click", function () {
        categoryInputs.forEach(input => {
            input.checked = false;
        });

        incomeRange.value = 1000000;
        incomeDisplay.textContent = "10,00,000";
        stateSelect.value = "all";
        searchInput.value = "";
        currentPage = 1;

        renderSchemes();
    });

    previousButton.addEventListener("click", function () {
        if (currentPage > 1) {
            currentPage--;
            renderSchemes();
        }
    });

    nextButton.addEventListener("click", function () {
        const totalPages = Math.ceil(getFilteredCards().length / pageSize);

        if (currentPage < totalPages) {
            currentPage++;
            renderSchemes();
        }
    });

    renderSchemes();
})();

function toggleSaveScheme(button) {
    var schemeId = Number(button.getAttribute("data-scheme-id"));
    if (!schemeId) return;

    button.disabled = true;
    fetch("<%= ResolveUrl("~/Pages/Schemes.aspx/ToggleSaveScheme") %>", {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=utf-8" },
        body: JSON.stringify({ schemeId: schemeId })
    })
    .then(function (res) { return res.json(); })
    .then(function (data) {
        var result = data && data.d ? data.d : data;
        if (result && result.success) {
            if (result.saved) {
                button.classList.add("saved");
                button.textContent = "✓ Saved";
            } else {
                button.classList.remove("saved");
                button.textContent = "☆ Save Scheme";
            }
        } else if (result && result.message) {
            alert(result.message);
        }
    })
    .catch(function () {
        alert("Unable to update saved scheme right now. Please try again.");
    })
    .finally(function () {
        button.disabled = false;
    });
}
</script>

</asp:Content>

