<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Compare.aspx.cs" Inherits="gram_sahayak.Pages.Compare" %>




<asp:Content ID="CompareHead" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="../Content/Compare.css" rel="stylesheet" type="text/css" />
</asp:Content>

<asp:Content ID="CompareContent" ContentPlaceHolderID="MainContent" runat="server">

<section class="compare-page">
    <div class="compare-container">

        <div class="compare-heading">
            <h1>Compare Schemes Side by Side</h1>
            <p>Analyze multiple benefits and criteria to determine the absolute match for your family parameters.</p>
        </div>

        <div class="compare-selectors">
            <select class="scheme-select" id="schemeSelect1" aria-label="First scheme">
                <asp:Literal ID="litSelect1Options" runat="server" />
            </select>

            <select class="scheme-select" id="schemeSelect2" aria-label="Second scheme">
                <asp:Literal ID="litSelect2Options" runat="server" />
            </select>

            <select class="scheme-select" id="schemeSelect3" aria-label="Third scheme">
                <asp:Literal ID="litSelect3Options" runat="server" />
            </select>
        </div>

        <div class="compare-table-wrapper">
            <table class="compare-table">
                <thead>
                    <tr>
                        <th>Scheme Name</th>
                        <th id="name1">PM Kisan Samman Nidhi</th>
                        <th id="name2">Ayushman Bharat (PM-JAY)</th>
                        <th id="name3">Pradhan Mantri Awas Yojana (Rural)</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <th>Category</th>
                        <td id="category1"></td>
                        <td id="category2"></td>
                        <td id="category3"></td>
                    </tr>
                    <tr>
                        <th>Key Benefits</th>
                        <td id="benefit1"></td>
                        <td id="benefit2"></td>
                        <td id="benefit3"></td>
                    </tr>
                    <tr>
                        <th>Eligibility Age</th>
                        <td id="age1"></td>
                        <td id="age2"></td>
                        <td id="age3"></td>
                    </tr>
                    <tr>
                        <th>Income Limit Status</th>
                        <td id="income1"></td>
                        <td id="income2"></td>
                        <td id="income3"></td>
                    </tr>
                    <tr>
                        <th>Target Citizens</th>
                        <td id="target1"></td>
                        <td id="target2"></td>
                        <td id="target3"></td>
                    </tr>
                    <tr>
                        <th>Required Docs</th>
                        <td id="docs1"></td>
                        <td id="docs2"></td>
                        <td id="docs3"></td>
                    </tr>
                    <tr>
                        <th>Application Mode</th>
                        <td id="mode1"></td>
                        <td id="mode2"></td>
                        <td id="mode3"></td>
                    </tr>
                    <tr class="apply-row">
                        <th></th>
                        <td><a id="apply1" href="https://pmkisan.gov.in/" target="_blank" rel="noopener noreferrer">Apply Now ›</a></td>
                        <td><a id="apply2" href="https://nha.gov.in/" target="_blank" rel="noopener noreferrer">Apply Now ›</a></td>
                        <td><a id="apply3" href="https://pmayg.nic.in/" target="_blank" rel="noopener noreferrer">Apply Now ›</a></td>
                    </tr>
                </tbody>
            </table>
        </div>

        <p class="compare-note">
            Eligibility depends on the official scheme rules and verification by the relevant authority.
        </p>

    </div>
</section>

<script>
    (function () {
        "use strict";

        const schemes = <asp:Literal ID="litSchemesJson" runat="server" Text="{}" />;

        function setText(id, value) {
            document.getElementById(id).textContent = value;
        }

        function updateColumn(index, key) {
            const scheme = schemes[key];
            if (!scheme) return;

            setText("name" + index, scheme.name);
            setText("category" + index, scheme.category);
            setText("benefit" + index, scheme.benefit);
            setText("age" + index, scheme.age);
            setText("income" + index, scheme.income);
            setText("target" + index, scheme.target);
            setText("docs" + index, scheme.docs);
            setText("mode" + index, scheme.mode);

            const applyLink = document.getElementById("apply" + index);
            applyLink.href = scheme.url;
            applyLink.setAttribute("aria-label", "Visit official website for " + scheme.name);
        }

        function updateComparison(changedSelect) {
            const selects = [
                document.getElementById("schemeSelect1"),
                document.getElementById("schemeSelect2"),
                document.getElementById("schemeSelect3")
            ];

            if (changedSelect) {
                const chosen = changedSelect.value;
                const duplicate = selects.some(function (select) {
                    return select !== changedSelect && select.value === chosen;
                });

                if (duplicate) {
                    const replacement = Array.from(changedSelect.options).find(function (option) {
                        return !selects.some(function (select) {
                            return select !== changedSelect && select.value === option.value;
                        });
                    });

                    if (replacement) {
                        changedSelect.value = replacement.value;
                    }
                }
            }

            const selectedValues = selects.map(function (select) {
                return select.value;
            });

            selects.forEach(function (select) {
                Array.from(select.options).forEach(function (option) {
                    option.disabled = selectedValues.includes(option.value) &&
                        option.value !== select.value;
                });
            });

            selects.forEach(function (select, index) {
                updateColumn(index + 1, select.value);
            });
        }

        const selects = document.querySelectorAll(".scheme-select");

        selects.forEach(function (select) {
            select.addEventListener("change", function () {
                updateComparison(select);
            });
        });

        updateComparison();
    })();
</script>

</asp:Content>

