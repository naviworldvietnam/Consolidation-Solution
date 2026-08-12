---
applyTo: "**/*.al"
description: "AL coding rules — cloud readiness, events, performance, error handling, UI"
---

# AL Coding Rules

> Applies to all `.al` files. Read in addition to the core `.github/copilot-instructions.md`.

---

## 1. Cloud-Readiness (SaaS-Compatible)

### Allowed
- ✅ `tableextension`, `pageextension`, `enumextension`, `reportextension`
- ✅ **Event Subscribers** (`[EventSubscriber(...)]`) instead of modifying base app
- ✅ `HttpClient` + `HttpRequestMessage` / `HttpResponseMessage` for HTTP
- ✅ `IsolatedStorage` for secrets (never a normal table field)
- ✅ `Job Queue Entry` / `Task Scheduler` for background work

### Banned
- ❌ **`DotNet` types** — not supported in SaaS sandboxed environment
- ❌ **`File`, `AutomationObject`, `OCX`, COM** — not supported
- ❌ **Direct SQL queries** — use AL Record API only
- ❌ **Heavy work in `OnCompanyOpen` / `OnCompanyClose`** — discouraged (slows every session start); move to Job Queue or on-demand triggers
- ❌ **Direct insert into `Profile` table** — use `Profile` object instead
- ❌ **Requiring `SUPER`** for setup or usage of the extension
- ❌ **`asserterror`** outside test codeunits

> **Source:** Microsoft Learn — *Rules and guidelines for AL code*.

---

## 2. Event-Driven Pattern

```al
[EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterPostSalesDoc', '', false, false)]
local procedure HandleAfterPostSalesDoc(var SalesHeader: Record "Sales Header"; ...)
begin
    // custom logic
end;
```

Rules:
- Subscriber procedures must be `local`
- `IncludeSender = false` unless explicitly needed
- Group subscribers in dedicated codeunits per domain (`NWVSalesEvents`, `NWVPurchaseEvents`)
- One subscriber = one responsibility; avoid multi-purpose handlers
- Subscribers must be **idempotent and side-effect aware** — base app may invoke them in unexpected sequences

---

## 3. Performance Rules

### Do
- ✅ `SetLoadFields()` before `Get`/`FindSet` when only specific fields are needed (partial records, runtime 6.0+)
- ✅ `SetCurrentKey()` matching your filter to ensure index usage
- ✅ `FindSet(false)` for read-only loops, `FindSet(true)` only when modifying
- ✅ `IsEmpty()` to check for existence — **not** `Count = 0` or `FindFirst`
- ✅ Calculate aggregates with `CalcSums` / SIFT instead of looping
- ✅ Use `TempBlob` for in-memory file/blob processing

### Don't
- ❌ Call `CalcFields` inside a loop — calculate once outside when possible
- ❌ Perform DB calls inside `OnValidate` triggers when avoidable
- ❌ Loop over BLOB or FlowField data unless necessary
- ❌ Use nested `FindSet` over large tables — flatten with joined queries or temporary tables

```al
// ✅ Correct — SetLoadFields must be called before any DB hit (Get/FindSet/...)
Item.SetLoadFields("No.", Description, "Unit Price");
Item.SetCurrentKey("Item Category Code");
Item.SetRange("Item Category Code", CategoryCode);
if Item.FindSet() then
    repeat
        // process
    until Item.Next() = 0;

// ❌ Wrong
if Item.Count > 0 then ...     // use IsEmpty()
if Item.FindFirst() then ...   // existence check — use IsEmpty()
```

> **Source:** Microsoft Learn — `Record.SetLoadFields()`, `Record.IsEmpty()`.

---

## 4. Error Handling

- Define `Label` constants with role suffix (`Err`, `Msg`, `Qst`, `Tok`); never hard-code message strings inside `Error()`
- Use `TestField` / `FieldError` for field-level validation
- Use `ErrorInfo` (collectible errors) for modern UX flows where multiple errors should be aggregated
- Do not silently swallow errors — log via telemetry or rethrow
- Wrap user-facing messages in `StrSubstNo` for parameter substitution (never string concatenation)

```al
var
    MissingCustNoErr: Label 'Customer No. must not be empty.';
    OrderTooOldErr: Label 'Order %1 dated %2 is older than the allowed window of %3 days.',
                          Comment = '%1 = Order No., %2 = Date, %3 = Days';
begin
    SalesHeader.TestField("Sell-to Customer No.");
    if SalesHeader."Order Date" < CalcDate('-30D', Today) then
        Error(OrderTooOldErr, SalesHeader."No.", SalesHeader."Order Date", 30);
end;
```

### ErrorInfo (collectible errors)

```al
var
    ErrInfo: ErrorInfo;
begin
    ErrInfo.Message := 'Posting Date cannot be in a closed period.';
    ErrInfo.DetailedMessage := 'Period 2025-12 was closed on 2026-01-15.';
    ErrInfo.AddAction('Open Periods', Codeunit::"NWV Period Opener", 'OpenPeriod');
    ErrInfo.Collectible := true;
    Error(ErrInfo);
end;
```

---

## 5. Procedure Visibility

- Default to `local`
- Expose as `internal` for cross-codeunit use within the same extension
- Only `public` when consumed by other extensions
- Apply `[NonDebuggable]` to procedures handling secrets
- Apply `[Obsolete('reason', 'version')]` when deprecating, with at least one major-version grace period

---

## 6. Data Classification (REQUIRED)

Every field of `FieldClass = Normal` must declare `DataClassification`. `ToBeClassified` is a validation failure.

| Value | Use for |
|---|---|
| `CustomerContent` | Default for most customer business data |
| `EndUserIdentifiableInformation` | End-user PII |
| `EndUserPseudonymousIdentifiers` | User IDs, GUIDs |
| `OrganizationIdentifiableInformation` | Tax IDs, company info |
| `SystemMetadata` | System-generated metadata |
| `AccountData` | Credentials and sensitive auth data |

```al
field(50100; "Customer Tax ID"; Code[20])
{
    Caption = 'Customer Tax ID';
    DataClassification = OrganizationIdentifiableInformation;
}
```

> **Source:** Microsoft Learn — *Classifying Data*.

---

## 7. UI / Pages

- Always set `ApplicationArea` (`All` or specific tags like `#Basic, #Suite`) on controls, fields, and actions — pages won't appear in the UI without it
- Set `UsageCategory` on list pages and reports so they appear in **Tell Me / search**
- Use `addfirst` / `addlast` when placing new actions on existing pages — avoids breakage on base-app changes
- Action structure: Promoted Action Categories (modern UX), Processing, Reports, Navigation
- Use FactBoxes for related lookup data
- Every `Caption` must have a corresponding entry in the XLIFF translation file
- Use `Tooltip` on every control — required by AppSourceCop

```al
field("NWV Loyalty Points"; Rec."NWV Loyalty Points")
{
    ApplicationArea = All;
    ToolTip = 'Specifies the loyalty points the customer has accumulated.';
}
```

> **Source:** Microsoft Learn — *Application Area guidance*, *Placing Actions and Controls*, *Working with Translation Files*.

---

## 8. Common Patterns / Recipes

### Setup table (singleton)

```al
table 50110 "NWV Sales Setup"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Primary Key"; Code[10]) { DataClassification = SystemMetadata; }
        field(10; "Default Loyalty %"; Decimal) { DataClassification = CustomerContent; }
    }
    keys { key(PK; "Primary Key") { Clustered = true; } }

    procedure GetSetup()
    begin
        if not Get() then begin
            Init();
            Insert();
        end;
    end;
}
```

### Number Series

```al
NoSeriesMgt.InitSeries(SalesSetup."NWV Loyalty Nos.", xRec."No. Series",
                      0D, "No.", "No. Series");
```

### Dialog progress

```al
var
    ProgressDialog: Dialog;
begin
    ProgressDialog.Open('Processing #1##### of #2#####');
    ProgressDialog.Update(2, TotalCount);
    foreach ... do begin
        ProgressDialog.Update(1, Counter);
        ...
    end;
    ProgressDialog.Close();
end;
```

### Background work (StartSession)

```al
StartSession(SessionId, Codeunit::"NWV Loyalty Calc", CompanyName);
```

---

## 9. Files & Streams (cloud-safe)

- ❌ Never use `File` directly (banned in SaaS)
- ✅ Use `TempBlob` + `InStream` / `OutStream`
- ✅ For uploads/downloads: global `UploadIntoStream` / `DownloadFromStream` functions

```al
var
    TempBlob: Codeunit "Temp Blob";
    OutStr: OutStream;
    InStr: InStream;
    FileName: Text;
begin
    TempBlob.CreateOutStream(OutStr);
    OutStr.WriteText('Hello, world!');
    TempBlob.CreateInStream(InStr);
    FileName := 'export.txt';
    DownloadFromStream(InStr, '', '', '', FileName);
end;
```

---

## 10. Code Review Checklist (before commit)

- [ ] All four analyzers pass: CodeCop, AppSourceCop, PerTenantExtensionCop, UICop
- [ ] Every new object has registered affix
- [ ] Every new field has `DataClassification`
- [ ] Every UI control has `ApplicationArea` and `Tooltip`
- [ ] No `DotNet`, no `File`, no direct SQL
- [ ] Procedures default to `local`; only widen visibility with reason
- [ ] No hard-coded strings in `Error()` / `Message()` — all via `Label`
- [ ] All `Label` strings have `Comment` if they contain `%1, %2, …`
- [ ] No DB calls inside `OnValidate` if avoidable
- [ ] `IsEmpty` instead of `Count = 0` or `FindFirst` for existence
- [ ] `SetLoadFields` used in read-only paths
- [ ] Public procedures have XML doc-comments
- [ ] No `OnBefore/OnAfterCompanyOpen` subscriptions
- [ ] Test coverage for new business logic
