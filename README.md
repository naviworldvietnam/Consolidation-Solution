# AL-Go Per Tenant Extension Template

This template repository can be used for managing Per-tenant Extensions (PTEs) for Business Central.

Please go to https://aka.ms/AL-Go to learn more.

## Contributing

Please read [this](https://github.com/microsoft/AL-Go/blob/main/Scenarios/Contribute.md) description on how to contribute to AL-Go for GitHub.

We do not accept Pull Requests on the template repository directly.

## Gross margin calculation

Report 77001, **NWV Calculate Gross Margin**, runs `CalculateGrossAmout` for the
selected year, month, and Business Units (multiple codes separated by `|`).
Leave Business Unit blank to include all G/L Entries, including entries with
blank or unregistered Global Dimension 1 codes; groups remain separate by BU.
It uses only local G/L Entries on the configured IC Revenue or IC COGS accounts
within that month to identify distinct IC partner/product category groups.
Business Unit maps to Global Dimension 1 Code, IC Partner maps to Business Unit
Code, and Product Category maps to Global Dimension 2 Code on G/L Entry.
Configured IC Partner and Product Category restrict group discovery.
No Inventory API, URL, or OAuth configuration is required; inventory-specific
Entity and entry-type filters do not apply.
Revenue and COGS are calculated from G/L entries within the selected month using
the same account and dimension mapping as the IC inventory valuation page.
Results are inserted or updated in table 77012, **NWV Consol Gross Margin**.
Rerunning preserves existing **Custom % GM** and **Note** values; groups not
found in the filtered G/L Entries are left unchanged. When setup uses IC Partner calculation,
Product Category is blank and is not included in the G/L filters.

After page 77006 inserts an API valuation line, it matches table 77012 by
the year/month of the line's Posting Date, Business Unit Code, IC Partner Code,
and Product Category. The first matching nonzero **Custom % GM** overrides
the valuation's **% GM** and recalculates **UPI Amount**. No matching nonzero
value (or a blank Posting Date) leaves the valuation unchanged.
