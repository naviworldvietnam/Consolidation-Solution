---
applyTo: "**/Upgrade/**, **/*Upgrade*.al, **/*Install*.al"
description: "Upgrade & install codeunits — schema changes, data migration, breaking changes"
---

# Upgrade & Install Rules

> Applies to upgrade and install codeunits, plus any schema changes that require migration. Read in addition to `.github/copilot-instructions.md` and `al-coding.instructions.md`.

---

## 1. When You Need an Upgrade Codeunit

Trigger an upgrade codeunit whenever a new version of the extension changes the **shape or meaning** of stored data:

- New required field with a non-default value derived from existing data
- Renamed field (the rename is field-level metadata; old data must be moved/copied)
- Field type narrowed (e.g., `Decimal → Integer`)
- Enum value renamed or removed
- New option introduced that replaces an old text-based status
- Setup table seeded for the first time
- New permission set assigned to existing roles

**No upgrade codeunit needed** for purely additive changes: new optional fields, new pages, new reports.

---

## 2. Codeunit Skeleton

```al
codeunit 50190 "NWV Upgrade Mgt"
{
    Subtype = Upgrade;

    trigger OnUpgradePerCompany()
    var
        AppInfo: ModuleInfo;
        FromVersion: Version;
    begin
        NavApp.GetCurrentModuleInfo(AppInfo);
        FromVersion := AppInfo.DataVersion;

        if FromVersion.Major < 2 then
            UpgradeTo_2_0();

        if FromVersion < Version.Create(2, 1, 0, 0) then
            UpgradeTo_2_1();
    end;

    trigger OnUpgradePerDatabase()
    begin
        // database-scoped upgrades (rare for extensions)
    end;

    local procedure UpgradeTo_2_0()
    begin
        if HasUpgradeTag(GetUpgrade_2_0_Tag()) then exit;
        // ... migration ...
        SetUpgradeTag(GetUpgrade_2_0_Tag());
    end;
    ...
}
```

Rules:
- Subtype = `Upgrade`
- Per-company logic in `OnUpgradePerCompany`, per-database in `OnUpgradePerDatabase`
- **Always guard each step with an upgrade tag** (see next section) — upgrades may run more than once
- Read the **previous** module version via `NavApp.GetCurrentModuleInfo().DataVersion`

---

## 3. Upgrade Tags (idempotency)

Use **Upgrade Tags** so each migration step runs at most once per company.

```al
codeunit 50191 "NWV Upgrade Tags"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", 'OnGetPerCompanyUpgradeTags', '', false, false)]
    local procedure RegisterTags(var PerCompanyUpgradeTags: List of [Code[250]])
    begin
        PerCompanyUpgradeTags.Add(GetUpgrade_2_0_Tag());
        PerCompanyUpgradeTags.Add(GetUpgrade_2_1_Tag());
    end;

    procedure GetUpgrade_2_0_Tag(): Code[250]
    begin
        exit('NWV-Sales-Loyalty-Migrate-2.0-20260301');
    end;
}
```

Rules:
- Tag format: `<Affix>-<Module>-<Topic>-<Version>-<YYYYMMDD>`
- Always check `if UpgradeTag.HasUpgradeTag(...) then exit;` at the top of each step
- Always call `UpgradeTag.SetUpgradeTag(...)` at the end of a successful step
- Never reuse a tag — once shipped, it lives forever

> **Source:** Microsoft Learn — *Upgrade Tags* and *Upgrading Extensions*.

---

## 4. Schema-Change Patterns

### Renaming a field

1. **Old version:** keep field as-is.
2. **New version:**
   - Add the new field (new ID, new name)
   - In the upgrade codeunit, copy data from old → new field, then clear the old field
   - Mark the old field `[Obsolete('Replaced by NewField', '<version>')]`
   - Remove the old field **only after one major version** of obsolete grace period

### Changing a field's data type

- Same pattern as renaming — never modify the type in place; introduce a new field
- Validate the migration carefully (out-of-range values must be handled, not silently truncated)

### Removing a field

- Mark `[Obsolete('Reason', '<version>')]` for at least one major version
- Only delete after the obsolete period — never break customers on minor upgrade

### Renaming an enum value

- Add the new value, mark the old one obsolete
- Migrate stored references via upgrade codeunit
- Remove the old value after one major release

---

## 5. Install Codeunit

Use an install codeunit (`Subtype = Install`) for **first-time** setup that should not run again on upgrade:

```al
codeunit 50180 "NWV Sales Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        AppInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(AppInfo);
        if AppInfo.DataVersion = Version.Create(0, 0, 0, 0) then
            FirstInstall();        // brand-new install
        // upgrade installs reach the upgrade codeunit, not here
    end;

    local procedure FirstInstall()
    begin
        SeedDefaultLoyaltyTiers();
        InitializeNoSeries();
        AssignDefaultPermissionsToAdminRole();
    end;
}
```

---

## 6. Data Migration Rules

- **Never** assume the source data is clean — defensively skip / quarantine bad rows
- Wrap each table migration in its own procedure with its own upgrade tag, so a partial failure can be retried at row granularity
- **Performance:** migrations run during the upgrade window; respect performance rules from `al-coding.instructions.md` (`SetLoadFields`, `FindSet(false)` / `FindSet(true)`, no `CalcFields` in loops)
- **Logging:** emit `Session.LogMessage` at start, end, and every N rows so support can debug failures
- **Atomicity:** group related changes inside a single procedure so they commit together; if one row fails, prefer to **fail loudly** rather than leave half-migrated state

---

## 7. Breaking Changes — Compatibility Window

For AppSource:
- **Mark obsolete for at least one major version** before removing
- Document deprecations in `CHANGELOG.md` and the next-version README
- Include a **deprecation warning telemetry event** so consumers see they are using obsolete API

```al
[Obsolete('Use CalculateLoyaltyDiscountV2 with currency parameter', '24.0')]
procedure CalculateLoyaltyDiscount(CustomerNo: Code[20]): Decimal
```

---

## 8. Testing Upgrades

- For every upgrade codeunit, write a **upgrade test** that:
  1. Inserts the "old shape" data via SQL-like raw inserts (using an explicit setup procedure)
  2. Runs the upgrade procedure
  3. Asserts the "new shape" data is correct, the old field cleared
- Run upgrade tests on at least the **previous major** version's data shape

---

## 9. Anti-Patterns

- ❌ Mutating a field type in place — must add a new field and migrate
- ❌ Deleting fields without an obsolete grace period
- ❌ Running upgrade logic without an upgrade tag (will re-run on every restart)
- ❌ Putting upgrade logic in `OnInstall` (won't run for upgrades)
- ❌ Putting first-install seeding in `OnUpgrade` (won't run for new installs)
- ❌ Long-running synchronous migration with no logging — support cannot triage if it stalls
- ❌ Reusing upgrade tags across versions — once a tag has shipped, it is permanent

---

## 10. Pre-Release Checklist

- [ ] Every schema change has an upgrade procedure
- [ ] Every upgrade procedure is gated by an upgrade tag
- [ ] All upgrade tags registered in `OnGetPerCompanyUpgradeTags` / `OnGetPerDatabaseUpgradeTags`
- [ ] Old fields marked `[Obsolete]` (not deleted)
- [ ] Tested upgrade from previous **major** version on a copy of production data
- [ ] Telemetry events fire at upgrade start, end, per-table-start, per-table-end
- [ ] CHANGELOG.md documents the migration and any deprecations
- [ ] Rollback plan documented (most upgrades are one-way, so the plan may be "restore from backup" — say so explicitly)
