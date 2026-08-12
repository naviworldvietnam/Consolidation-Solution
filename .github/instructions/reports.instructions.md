---
applyTo: "**/Reports/**, **/*.report.al, **/*.reportextension.al, **/*.rdlc, **/*.docx"
description: "Reports — RDLC vs Word layouts, Report Extension, Report Selection, performance"
---

# Reports Rules

> Applies to report objects, report extensions, and layout files. Read in addition to `.github/copilot-instructions.md` and `al-coding.instructions.md`.

---

## 1. Layout Choice

| Layout type | Use when | Notes |
|---|---|---|
| **Word (`.docx`)** | Letters, invoices, customer-facing documents that the customer must edit | Default for posted documents (sales invoice, purchase order, …); customer can edit in Word |
| **RDLC (`.rdlc`)** | Pixel-perfect, complex grouping, charts, multi-page subreports | Engineering / accounting reports |
| **Excel (`.xlsx` via Layout Type = Excel)** | Data-export reports, pivot-friendly outputs | Available in BC 22.0+ |

Rules:
- **Always provide a default layout** — `DefaultRenderingLayout` property
- **Multiple layouts allowed** — declare each in `rendering` section
- Customers can override via **Report Layout Selection** page (no code change needed)

```al
report 50140 "NWV Loyalty Statement"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = WordLayout;

    rendering
    {
        layout(WordLayout)
        {
            Type = Word;
            LayoutFile = './Layouts/NWVLoyaltyStatement.docx';
        }
        layout(RDLCLayout)
        {
            Type = RDLC;
            LayoutFile = './Layouts/NWVLoyaltyStatement.rdlc';
        }
    }

    dataset { ... }
    requestpage { ... }
}
```

---

## 2. Report Extension

Use `reportextension` to add columns, dataitems, or layouts to existing base-app reports — never copy the base report.

```al
reportextension 50141 "NWV Sales Invoice Ext" extends "Standard Sales - Invoice"
{
    dataset
    {
        add(Header)
        {
            column(NWVLoyaltyPoints; "Sell-to Customer"."NWV Loyalty Points") { }
        }
    }

    rendering
    {
        layout(NWVCustomLayout)
        {
            Type = Word;
            LayoutFile = './Layouts/NWVSalesInvoice.docx';
        }
    }
}
```

---

## 3. Report Selection

For posted documents, register the report in the appropriate **Report Selection** table (Sales, Purchase, Service, Bank, …) so it appears in the Print/Send pickers.

- Use a setup codeunit or **install codeunit** to insert the default `Report Selection` row on first run
- Never assume the customer will configure this manually — automate the default

---

## 4. Performance

- Use `SetLoadFields` on `dataitem` records — only load fields used in dataset/layout
- Filter early via `DataItemTableView` or `DataItemLink`, not in `OnAfterGetRecord`
- For large reports, consider **printing in batches** (e.g., one customer per email) via Job Queue
- Avoid `CalcFields` per row when a `FlowField` total can be computed once at the dataitem trigger

---

## 5. Request Page

- Set `ApplicationArea` and `ToolTip` on every field
- Provide **smart defaults** so the user can hit "Preview" without filling fields
- Persist last-used filters via `RunRequestPage` patterns where useful
- Currency fields: respect `Currency."Amount Rounding Precision"`

---

## 6. Localization

- Every label in `dataset` and `requestpage` must be a `Label` — translatable via XLIFF
- Number / date / currency formats: rely on user's regional settings; never hard-code `dd/MM/yyyy` in layout strings
- Vietnamese reports: include `vi-VN.xlf` translations for all labels
- For tax reports (E-Invoice, VAT report), match the **exact wording mandated by Tổng cục Thuế** — verify with finance team before shipping

---

## 7. Document Reports — UX Rules

- **Email-friendly:** the rendered output should attach cleanly to an email; avoid huge images
- **Print-friendly:** A4 default paper; margins consistent with base BC reports
- **Page numbering:** "Page X of Y" on every page
- **Company info:** pull from `Company Information` table — never hard-code

---

## 8. Anti-Patterns

- ❌ Copying a base-app report instead of using `reportextension`
- ❌ Hard-coding company name, address, logo in the layout file
- ❌ Inline SQL-like queries via `Query` objects when a simple report dataset would do
- ❌ Calling `CalcFields` on every row inside `OnAfterGetRecord`
- ❌ Mixing translation strings into layout XML — always go through XLIFF
- ❌ Forgetting `UsageCategory` — the report won't appear in **Tell Me / search**
