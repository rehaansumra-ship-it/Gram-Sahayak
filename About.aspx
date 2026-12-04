<%@ Page Title="About Gram Sahayak" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="About.aspx.cs" Inherits="gram_sahayak.About" %>

<asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="<%= ResolveUrl("~/Content/Site.css") %>" rel="stylesheet" />
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <section style="max-width: 960px; margin: 40px auto; padding: 32px; background: #ffffff; border-radius: 14px; box-shadow: 0 6px 24px rgba(0, 0, 0, 0.06);">
        <span style="display: inline-block; font-size: 12px; font-weight: 700; letter-spacing: 0.8px; color: #176b45; background: #e9f7ee; padding: 5px 12px; border-radius: 999px; margin-bottom: 12px;">
            ABOUT THE PORTAL
        </span>
        <h1 style="margin: 0 0 12px; color: #173d2b; font-size: 28px;">Gram Sahayak (ગ્રામ સહાયક)</h1>
        <p style="color: #4b5563; font-size: 15px; line-height: 1.7; margin-bottom: 20px;">
            Gram Sahayak is a citizen facilitation portal designed to help rural households and CSC operators discover
            Central and Gujarat State welfare schemes, check preliminary eligibility, compare benefits side by side,
            and reach district administration support desks.
        </p>

        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-top: 24px;">
            <div style="padding: 18px; border: 1px solid #e5ebe6; border-radius: 10px; background: #f9fbf9;">
                <h3 style="margin: 0 0 8px; color: #176b45; font-size: 16px;">Scheme Discovery</h3>
                <p style="margin: 0; font-size: 13.5px; color: #4b5563;">Browse verified agriculture, healthcare, housing, education, pension, and women welfare schemes.</p>
            </div>
            <div style="padding: 18px; border: 1px solid #e5ebe6; border-radius: 10px; background: #f9fbf9;">
                <h3 style="margin: 0 0 8px; color: #176b45; font-size: 16px;">Eligibility Wizard</h3>
                <p style="margin: 0; font-size: 13.5px; color: #4b5563;">Answer simple household questions and save matched schemes directly to your citizen profile.</p>
            </div>
            <div style="padding: 18px; border: 1px solid #e5ebe6; border-radius: 10px; background: #f9fbf9;">
                <h3 style="margin: 0 0 8px; color: #176b45; font-size: 16px;">District Support</h3>
                <p style="margin: 0; font-size: 13.5px; color: #4b5563;">Find Gujarat district collectorate contacts and submit inquiries through our support desk.</p>
            </div>
        </div>
    </section>
</asp:Content>
