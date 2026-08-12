---
applyTo: "**/Test/**/*.al, **/*Test*.al, **/*.test.al"
description: "AL test codeunits — structure, libraries, GIVEN-WHEN-THEN, coverage"
---

# Testing Rules

> Applies to all test AL files. Read in addition to `.github/copilot-instructions.md` and `al-coding.instructions.md`.

---

## 1. Structure

- Test codeunits: `Subtype = Test`
- Object ID range:
  - **AppSource test app:** use the ID range Microsoft assigned to the test app (typically the next 1,000 IDs after the production app range, requested via Partner Center)
  - **Per-Tenant Extension (PTE) tests:** `50000–99999` (same range as the PTE itself)
  - The historical `130000–149999` range is reserved for the **Microsoft test toolkit / libraries** — do not use it for partner extensions unless Microsoft has assigned it to you
- One test codeunit per business-logic codeunit being tested
- Naming: `<Affix><Module><Topic>Tests` → `NWVSalesLoyaltyTests`
- Test procedures: `[Test]` attribute, descriptive name describing scenario

```al
codeunit 130100 "NWV Sales Loyalty Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    ...
}
```

---

## 2. Test Procedure Pattern

- Apply `[TransactionModel(TransactionModel::AutoRollback)]` to keep tests isolated
- Follow **GIVEN-WHEN-THEN** with explicit comments
- Naming: `<UnitUnderTest>_<Scenario>_<ExpectedResult>`

```al
[Test]
[TransactionModel(TransactionModel::AutoRollback)]
procedure CalculateDiscount_VipCustomer_Returns10Percent()
var
    Customer: Record Customer;
    DiscountPct: Decimal;
begin
    // [GIVEN] A VIP customer
    LibrarySales.CreateCustomer(Customer);
    Customer."NWV VIP" := true;
    Customer.Modify();

    // [WHEN] Discount is calculated
    DiscountPct := NWVDiscountMgt.CalculateDiscount(Customer."No.");

    // [THEN] Discount is 10%
    Assert.AreEqual(10, DiscountPct, 'VIP discount should be 10%');
end;
```

---

## 3. Microsoft Test Libraries

Use Microsoft's libraries instead of crafting test data by hand:

| Library | Purpose |
|---|---|
| `Library - Sales` | Customers, sales orders, posting |
| `Library - Purchase` | Vendors, purchase orders |
| `Library - Inventory` | Items, item ledger |
| `Library - ERM` | GL accounts, posting setup, dimensions |
| `Library - Random` | Random codes, numbers, decimals |
| `Library - Utility` | Generate GUIDs, dates, …|
| `Library - Assert` | `AreEqual`, `IsTrue`, `ExpectedError`, … |

```al
LibrarySales.CreateCustomer(Customer);
LibraryInventory.CreateItem(Item);
LibrarySales.CreateSalesHeader(SalesHeader, SalesHeader."Document Type"::Order, Customer."No.");
LibrarySales.CreateSalesLine(SalesLine, SalesHeader, SalesLine.Type::Item, Item."No.", LibraryRandom.RandInt(10));
```

---

## 4. Handlers

- Modal pages, confirms, messages must have handlers attached
- Handler procedure must be marked `[ConfirmHandler]`, `[MessageHandler]`, `[ModalPageHandler]`, `[StrMenuHandler]`, `[RequestPageHandler]`, `[ReportHandler]`

```al
[Test]
[HandlerFunctions('ConfirmYesHandler')]
procedure DeleteOrder_UserConfirms_OrderRemoved()
begin
    ...
end;

[ConfirmHandler]
procedure ConfirmYesHandler(Question: Text[1024]; var Reply: Boolean)
begin
    Reply := true;
end;
```

---

## 5. Negative Tests

Use `asserterror` to verify that an expected error is raised:

```al
[Test]
procedure PostOrder_NoCustomer_RaisesError()
var
    SalesHeader: Record "Sales Header";
begin
    // [GIVEN]
    SalesHeader.Init();
    SalesHeader."Document Type" := SalesHeader."Document Type"::Order;
    SalesHeader."No." := 'TEST-001';

    // [WHEN] / [THEN]
    asserterror NWVSalesPost.Post(SalesHeader);
    Assert.ExpectedError('Sell-to Customer No. must not be empty.');
end;
```

> `asserterror` is allowed inside test codeunits (Subtype = Test). It is **banned in production code** — see core rules.

---

## 6. Coverage Targets

- **≥ 80% coverage** on business-logic codeunits
- **100% on critical posting paths** (any codeunit that writes to G/L, Inventory Ledger, Customer Ledger)
- Every public procedure of a manager codeunit must have at least one happy-path and one negative test
- New bug fixes must come with a regression test that fails on the broken code and passes on the fix

---

## 7. Permissions in Tests

- `TestPermissions = Disabled` for unit tests
- For permission-validation tests, set `TestPermissions = Restrictive` and run with **ESSENTIAL** user — never `SUPER`
- Validate that the extension does not require `SUPER` to install or operate

---

## 8. Performance / Stress Tests

- Use `[Test]` with large data sets only in dedicated codeunits (not in the standard CI test suite)
- Mark them with a category attribute or naming convention (`*Stress*`, `*Perf*`)
- Run them out of band; do not block PR merge on them

---

## 9. Test Data Cleanup

- `TransactionModel::AutoRollback` cleans up automatically — preferred default
- For tests that span transactions, use `[TransactionModel(TransactionModel::AutoCommit)]` and explicit cleanup in `[Test]` procedure end
- Never depend on data left over from a previous test
