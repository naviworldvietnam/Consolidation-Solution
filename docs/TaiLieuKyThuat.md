# Tài Liệu Kỹ Thuật — NWVApp Consolidation Solution

> Giải pháp Hợp nhất Báo cáo Tài chính (Financial Consolidation) trên Microsoft Dynamics 365 Business Central  
> Nhà phát triển: **Naviworld Vietnam**

---

## 1. Tổng quan

**NWVApp Consolidation Solution** là extension AL cho Business Central, hỗ trợ nghiệp vụ **hợp nhất báo cáo tài chính** cho tập đoàn nhiều công ty (multi-company / multi Business Unit), bao gồm:

- Quản lý quan hệ **sở hữu** giữa công ty mẹ và công ty con (ownership %, control, minority interest).
- Quản lý **đầu tư & goodwill** theo từng Business Unit.
- Định nghĩa và chạy **bút toán loại trừ (Elimination)** giao dịch nội bộ (intercompany).
- Tính **UPI** (Unrealized Profit in Inventory — lãi chưa thực hiện trong hàng tồn kho liên công ty).
- Áp **tỷ giá hợp nhất** (Equity Rate / Composite Rate) khi consolidate.
- Nhập liệu từ **Excel** và **API** liên công ty.

### 1.1 Thông tin ứng dụng (app.json)

| Thuộc tính | Giá trị |
|---|---|
| App Name | NWVApp Consolidation Solution |
| Publisher | Naviworld Vietnam |
| Version | 27.0.260910.1 |
| App ID | d4ab086f-a752-4cc3-a987-564eb3d11fa4 |
| Runtime | 16.0 |
| Application | 27.0.0.0 |
| Platform | 1.0.0.0 |
| ID Range | 77000 – 77100 |
| Dependencies | (không có) |

### 1.2 Cấu trúc source code

```
src/
├─ codeunit/       (3)  Logic nghiệp vụ, import, event hooks
├─ enum/           (6)  Các kiểu liệt kê
├─ page/           (14) Giao diện người dùng, API, dialog
├─ pageextension/  (5)  Mở rộng trang chuẩn BC
├─ permissionset/  (1)  Bộ quyền
├─ report/         (1)  Report tính Elimination
├─ table/          (12) Mô hình dữ liệu
├─ tableextension/ (4)  Mở rộng bảng chuẩn BC
└─ xmlport/        (2)  Import Gen. Journal & IC Valuation
```

---

## 2. Kiến trúc & Luồng nghiệp vụ tổng thể

```mermaid
flowchart TD
    subgraph Setup[Cấu hình]
        A[Consolidate Setup 77001] 
        B[% Owner Ship 77000]
        C[Investment 77003]
        D[Elimination Rule 77004/77005]
        E[Consol Invt. Posting Grp. 77002]
    end

    subgraph DimCfg[Cấu hình Dimension]
        F[Elim Source Dim 77006]
        G[Elim Dest Dim 77007]
    end

    subgraph Data[Thu thập dữ liệu]
        H[IC Inv. Valuation UPI 77008]
        I[API Get IC Inventory 77011]
        J[Import Excel - XmlPort]
    end

    subgraph Calc[Xử lý]
        K[Report 77000<br/>Calculate Elimination]
        L[Elimination Entry 77009]
        M[Gen. Journal Line]
    end

    subgraph Consol[Hợp nhất chuẩn BC]
        N[Consolidate Wizard]
        O[Rate Buffer 77001<br/>Event Mgt 77002]
    end

    D --> K
    F --> K
    G --> K
    H --> K
    I --> H
    J --> H
    K --> L --> M
    B --> O
    O --> N
    A --> K
    A --> O
```

---

## 3. Mô hình dữ liệu (Tables)

### 3.1 Table 77000 — NWV % Onwer Ship
Lưu quan hệ sở hữu công ty mẹ/con, phương pháp hợp nhất và tỷ lệ lợi ích cổ đông thiểu số theo khoảng thời gian.

- **Primary Key:** `Child Entity`, `Parent Entity`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | Parent Entity | Code[20] | → Business Unit |
| 2 | Child Entity | Code[20] | → Business Unit |
| 3 | Onwer Ship % | Decimal | OnValidate: >50 → Control=true; `Minority Interest % = 100 - Onwer Ship %` |
| 4 | Control | Boolean | |
| 5 | Consolidate Method | Enum "NWV Consolidation Method" | |
| 6 | Minority Interest % | Decimal | Editable=false |
| 7 | Lock | Boolean | |
| 8 | From Date | Date | |
| 12 | To Date | Date | |

### 3.2 Table 77001 — NWV Consolidate Setup
Bảng cấu hình trung tâm (singleton) điều khiển hành vi hợp nhất, elimination, UPI, dimension và No. Series.

- **Primary Key:** `Primary Key`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | Primary Key | Code[10] | |
| 2 | Product Category | Code[20] | → Dimension |
| 3 | IC Revenue | Text[1024] | |
| 4 | IC COGS | Text[1024] | |
| 5 | NWV Elimination Diff. | Enum "NWV Elimination Diff." | |
| 6 | NWV Diff. GL Account | Code[20] | → G/L Account |
| 7 | NWV UPI Calculation | Enum "NWV UPI Calculation" | |
| 8 | NWV Cons. Trans. Method | Enum "NWV Cons. Trans. Method" | |
| 25 | NWV Entity Code | Code[20] | → Dimension |
| 26 | NWV IC Partner Code | Code[20] | → Dimension |
| 27 | IC Valuation Import Nos. | Code[20] | → No. Series |
| 28 | NWV IC Pair Dimension | Text[250] | OnLookup: multi-select dimension → `code1\|code2\|...` |
| 29 | NWV Calculate Dimension | Text[250] | OnLookup tương tự |
| 30 | NWV Consol. Journal Dim. | Text[250] | OnLookup tương tự |

- **Procedure:** `InsertIfNotExists()` (tạo bản ghi setup nếu chưa có); `LookupDimensionCodes()` (chọn nhiều dimension code, lưu dạng pipe-delimited).

### 3.3 Table 77002 — NWV Consol Invt. Posting Grp.
Mapping nhóm hạch toán tồn kho hợp nhất → tài khoản G/L tồn kho.

- **Primary Key:** `Code`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | Code | Code[20] | |
| 2 | Inventory G/L Account | Code[20] | → G/L Account |
| 3 | Description | Text[100] | |
| 4 | Active | Boolean | |

### 3.4 Table 77003 — NWV Investment
Lưu chỉ tiêu đầu tư và vòng đời goodwill theo từng BU.

- **Primary Key:** `BU`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | BU | Code[20] | → Business Unit |
| 2 | Year | Date | |
| 3 | Currency | Code[10] | → Currency |
| 4 | Investment Value | Decimal | OnValidate: `CalculateGoodWill()` |
| 5 | Opening (NCI) | Decimal | OnValidate: `CalculateGoodWill()` |
| 6 | Control Date Value | Decimal | OnValidate: `CalculateGoodWill()` |
| 7 | Goodwill | Decimal | Editable=false |
| 8 | Status | Enum "NWV Investment Status" | |
| 9 | Depreciation Goodwill | Decimal | OnValidate: `Closing Goodwill = Goodwill - Depreciation Goodwill` |
| 10 | Closing Goodwill | Decimal | Editable=false |

- **Công thức:** `Goodwill = (Investment Value + Opening (NCI)) - Control Date Value`.

### 3.5 Table 77004 — NWV Elimination Rule (Header)
Định nghĩa master cho logic loại trừ: kỳ tính, cách matching, nhật ký đích.

- **Primary Key:** `Code`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | Code | Code[20] | NotBlank |
| 2 | Description | Text[250] | |
| 3 | Effective Date | Date | |
| 4 | Expiration Date | Date | |
| 5 | Calculation Period | Option | Day, Week, Month(mặc định), Quarter, Year, Accounting Period |
| 6 | Matching Method | Option | Full Amount(mặc định), Match Amount |
| 7 | UPI | Boolean | |
| 8 | Active | Boolean | mặc định true |
| 9 | Journal Template Name | Code[20] | → Gen. Journal Template; đổi thì clear Batch |
| 10 | Journal Batch Name | Code[20] | → Gen. Journal Batch (lọc theo Template) |
| 11 | Source Code | Code[20] | → Source Code |

- **OnDelete:** xóa cascade sang Elim Source Dim, Elim Dest Dim, Elimination Rule Line.

### 3.6 Table 77005 — NWV Elimination Rule Line
Chỉ thị loại trừ ở mức dòng.

- **Primary Key:** `EL Code`, `EL Line No.`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | EL Code | Code[20] | → NWV Elimination Rule |
| 2 | EL Line No. | Integer | |
| 3 | Elimination Method | Option | Net Change(mặc định), Fixed Value |
| 4 | Source Account | Code[20] | (cho phép filter/wildcard) |
| 5 | Account Specification | Option | Source(mặc định), User Specified |
| 6 | Destination Account | Code[20] | → G/L Account |
| 7 | Dimension Specification | Option | Source(mặc định), User Specified |
| 8 | Fixed Amount | Decimal | |
| 9 | Currency Code | Code[10] | → Currency |
| 10 | Posting Description | Text[250] | |
| 11 | Posting Sign | Option | Reverse Sign(mặc định), Original Sign |
| 12 | Matching Pair Line No. | Integer | |

- **OnInsert:** tự cấp Line No. (+10000). **OnDelete:** xóa cascade source/dest dim.

### 3.7 Table 77006 — NWV Elim Source Dim / 3.8 Table 77007 — NWV Elim Dest Dim
Lưu dimension **nguồn** (điều kiện lọc khi tính) và **đích** (khi hạch toán) cho từng elimination line.

- **Primary Key (cả hai):** `EL Code`, `EL Line No.`, `Dimension Code`, `Dimension Value Code`

| Field | Tên | Kiểu | Ghi chú |
|---|---|---|---|
| 1 | EL Code | Code[20] | → NWV Elimination Rule |
| 2 | EL Line No. | Integer | → Rule Line (lọc theo EL Code) |
| 3 | Dimension Code | Code[20] | → Dimension |
| 4 | Dimension Value Code | Code[20] | → Dimension Value (lọc theo Dimension Code) |
| 5 | Dimension Value | Text[50] | Editable=false |
| 6 | Dimension Value Filter | Text[250] | Dãy giá trị động: `value1\|value2\|...` hoặc `<>''` |

> **Lưu ý:** `Dimension Value Filter` là điểm mấu chốt của cơ chế lọc dimension khi tính elimination (xem mục 5.4). Table 77007 có `OnInsert` chặn khi Dimension Specification = Source.

### 3.9 Table 77008 — NWV IC Inv. Valuation UPI
Bảng staging cho định giá tồn kho liên công ty & tính UPI.

- **Primary Key:** `Entry No.`, `Business Unit Code`
- **Key phụ:** `Posting Date`, `Inventory G/L Account`, `Business Unit Code`

| Field | Tên | Kiểu | | Field | Tên | Kiểu |
|---|---|---|---|---|---|---|
| 1 | Entry No. | Code[20] | | 13 | IC Cost Amount | Decimal |
| 2 | Posting Date | Date | | 14 | IC Unit Cost | Decimal |
| 3 | Business Unit Code | Code[20] | | 15 | Consolidated Inventory Value | Decimal |
| 4 | Inventory Posting Group | Code[20] | | 16 | UPI Amount | Decimal |
| 5 | Location Code | Code[20] | | 17 | Reversal | Boolean |
| 6 | Inventory G/L Account | Code[20] | | 18 | Variant Code | Code[10] |
| 7 | IC Partner Code | Code[20] | | 19 | Consol-Inventory G/L Account | Code[20] |
| 8 | Item No. | Code[20] | | 20 | % GM | Decimal |
| 9 | Ending Quantity | Decimal | | 21 | Product Category | Code[20] |
| 10 | Ending Inventory Value | Decimal | | 22 | Entry Type | Text[100] |
| 11 | Unit Cost | Decimal | | 23 | Entity | Code[20] |
| 12 | IC Sale Quantity | Decimal | | 24 | Adjustment | Code[20] |

### 3.10 Table 77009 — NWV Elimination Entry
Bảng giao dịch lưu bút toán elimination đã tính và trạng thái vòng đời journal.

- **Primary Key:** `Entry No.` (AutoIncrement)

Các trường chính: `Posting Date`, `Elimination Code`, `Elimination Line No.`, `Calculation Period`, `Matching Method`, `UPI`, `Business Unit Code`, `IC Partner Code`, `G/L Account`, `Currency Code`, `EL Calculated Amount(/LCY)`, `G/L Posted Amount(/LCY)`, `Dimension Set ID`, `Reversal`, `Reversed By Entry`, `Journal Template/Batch Name`, `Inserted to Journal`, `Posted to G/L`, `Deleted from Journal`, `Matching Pair Line No.`, `Is Diff. Amount`.

- **OnModify/OnDelete:** gọi `CheckAllowModifyEliminationEntry()` — chặn sửa/xóa khi đã đưa vào journal, trừ khi user có quyền `User Setup."NWV Mod Elim"`.

### 3.11 Table 77010 — NWV Temp Table
Bảng buffer tạm đa năng (nhiều slot Code/Text/Decimal/Date/Boolean/Integer) phục vụ xử lý dữ liệu trung gian (đặc biệt trong nhánh UPI). Có nhiều key phục vụ gom nhóm.

### 3.12 Table 77011 — NWV GL Account Temp
Bảng tạm nhẹ lưu tổ hợp G/L Account + Dimension Set ID phục vụ lọc dimension khi tính elimination.

- **Primary Key:** `No.`, `Dimension Set ID`

---

## 4. Table Extensions

| Object | Extend | Field bổ sung | Ý nghĩa |
|---|---|---|---|
| Tab-Ext 77000 | User Setup | `NWV Mod Elim` (Boolean) | Cho phép sửa/xóa Elimination Entry đã vào journal |
| Tab-Ext 77001 | G/L Entry | `NWV EL Code`, `NWV EL Entry No.`, `NWV EL Source Code` | Truy vết bút toán elimination sang G/L |
| Tab-Ext 77002 | Gen. Journal Line | `NWV Elimination Trans.`, `NWV EL Code`, `NWV EL Entry No.`, `NWV EL Calc. Amount(/LCY)`, `NWV EL Source Code`, `NWV Consol. Trans. Method` | Đánh dấu & truy vết dòng journal elimination; lưu phương pháp dịch tỷ giá |
| Tab-Ext 77003 | Business Unit | `NWV API Get IC Inventory`, `Client ID`, `Redirect URL`, `Client Secret Key`, `Tenant ID`, `NWV Equity Rate`, `NWV Composite Rate` | Cấu hình OAuth API + tỷ giá hợp nhất |

- **Tab-Ext 77002** có trigger `OnBeforeModify/OnBeforeDelete` (kiểm tra quyền) và `OnAfterDelete` (cập nhật cờ `Deleted from Journal`/`Inserted to Journal` trên Elimination Entry).

---

## 5. Logic nghiệp vụ (Codeunit & Report)

### 5.1 Codeunit 77000 — NWV OP Mngt.
Import dòng Gen. Journal từ file **Excel (.xlsx)**: đọc Excel Buffer → chuyển từng dòng thành text tab-delimited (UTF-8) → nạp qua XmlPort 77000.

Procedure chính: `ImportGenJournalLine`, `InitExcelBuff`, `ConvertExcel2OutStreamUnicode`, `GetExcelValueAsText`, `GetMaxRowFrmExcel`, và các helper `GetTotalCol/GetTotalRow/GetSeparator/ConvertExcelBuffer2UnicodeTextByRow`.

### 5.2 Codeunit 77001 — NWV Cons. Rate Buffer (SingleInstance)
Buffer tạm giữ tỷ giá **Equity/Composite** cho một Business Unit và "tiêm" vào record ngay tại `OnBeforeModify` của Business Unit.

- `Reset(BUCode)`, `SetEquityRate(...)`, `SetCompositeRate(...)`.
- `ApplyPendingRatesOnBusinessUnitModify` — subscriber `Business Unit.OnBeforeModifyEvent`.

### 5.3 Codeunit 77002 — NWV Consol. Event Mgt.
Hook vào codeunit chuẩn **Consolidate**:

1. `OnCreateAndPostGenJnlLineOnBeforeConsolidGLAccGet` — lưu `Consol. Translation Method` của G/L account nguồn vào Gen. Journal Line.
2. `OnBeforeTempDimSetEntryDelete` — tính lại `Amount` theo Consolidation % và quy đổi FCY→LCY bằng `NWV Equity Rate` hoặc `NWV Composite Rate`; cập nhật Description (amount gốc, tỷ giá, ngày).

### 5.4 Report 77000 — NWV Calculate Elimination
Report **ProcessingOnly** tính bút toán loại trừ, sinh `NWV Elimination Entry` và `Gen. Journal Line`. Request page nhận `Posting Date` (bắt buộc), `Business Unit Filter`, `Elimination Rule Filter`.

**Luồng end-to-end:**

```mermaid
flowchart TD
    S[OnPreReport: check Posting Date] --> P[OnPreDataItem: filter Rule Active + hiệu lực]
    P --> R{Với từng Rule}
    R --> PR[PrepareRuleForRun<br/>check quyền posting, data cũ]
    PR -->|UPI| U[RunCalculationUPI]
    PR -->|Không UPI| W[RunCalculationWOUPI]
    U --> E[InsertEliminationEntry]
    W --> E
    E --> J[InsertGenJournalLine]
    J --> POST[OnPostDataItem: thông báo số entry]
```

**5.4.1 Nhánh không UPI (`RunCalculationWOUPI`):**
1. Xác định kỳ bắt đầu (`ValidateDate`).
2. Với mỗi Rule Line có Source Dim: dựng tập **(Source Account × Dimension Set ID)** hợp lệ qua `GetSourceDimSetID_GLAccountList`.
3. Tính tổng `Amount` từ G/L Entry (`CalculateAmountBySourceDimensions`) theo account + Dimension Set ID + kỳ + BU filter.
4. Áp dấu (`ApplyPostingSign`), tạo `Elimination Entry`.
5. Xử lý **matching pair**: nếu một bên lớn hơn bên đối ứng thì tạo entry chênh lệch (`Is Diff. Amount`).
6. Sinh Gen. Journal Line; nếu Setup yêu cầu, cân phần chênh vào `NWV Diff. GL Account`.

**5.4.2 Nhánh UPI (`RunCalculationUPI`):**
1. `InsertUPIValuation`: duyệt Business Unit → sang từng company đọc Item Ledger Entry còn tồn (Purchase, Remaining Qty ≠ 0) → suy IC Partner từ dimension set → tính:
   - `UPI Amount = Cost Amount (Actual) - (IC Unit Cost × Remaining Quantity)`
   - Insert thêm **bút toán đảo chiều** vào ngày +1D (bắc cầu sang kỳ sau).
2. Gom dữ liệu valuation theo Inventory G/L Account + IC Partner + BU + Date vào `NWV Temp Table`.
3. Map qua từng Rule Line (theo account filter/match) → tạo Elimination Entry + Journal Line.

**5.4.3 Cơ chế lọc Dimension Set ID (điểm đặc thù):**
Thay vì lọc trực tiếp từng dimension value trên G/L Entry, report **truy trước tập Dimension Set ID** phù hợp với `Dimension Value Filter` (hỗ trợ `value1|value2|...` và `<>''`) từ các `Dimension Set Entry` **thực tế**, rồi `SetFilter("Dimension Set ID", ...)` khi `CalcSums(Amount)`. Cách này bảo toàn hiệu năng và bám đúng tổ hợp dimension đã ghi trên chứng từ gốc.

**Các procedure kiểm soát an toàn:** `EnsurePostingDateAllowed` (Allow Posting From/To), `EnsureNoPostedElimination` (cấm tính lại khi đã post G/L), `HasRecalculationData` + `DeleteRelatedData` (cơ chế rebuild có xác nhận).

---

## 6. Giao diện người dùng (Pages)

| Page | Loại | SourceTable | Mục đích chính |
|---|---|---|---|
| 77000 % Onwer Ship | Worksheet | NWV % Onwer Ship | Quản lý sở hữu; action Lock/Unblock |
| 77001 Investment List | Worksheet | NWV Investment | Đầu tư/goodwill; action Release/Reopen |
| 77002 Elimination Rule | Card | NWV Elimination Rule | Header rule + subpage lines |
| 77003 Elimination Rule Sub | ListPart | NWV Elimination Rule Line | Lines; action mở Source/Dest Dim |
| 77004 Elim Source Dim | List | NWV Elim Source Dim | Khai báo dimension nguồn |
| 77005 Elim Dest Dim | List | NWV Elim Dest Dim | Khai báo dimension đích |
| 77006 IC Inv. Valuation UPI | List | NWV IC Inv. Valuation UPI | Action **Get IC Inventory** (API) & **Import Excel** |
| 77007 Elimination Entry | List | NWV Elimination Entry | Xem entry; action Calculate Elimination |
| 77008 Elimination Rules | List | NWV Elimination Rule | Danh sách rule → card 77002 |
| 77009 Consol Invt. Posting Grp. | Worksheet | NWV Consol Invt. Posting Grp. | Mapping nhóm tồn kho hợp nhất |
| 77010 Consolidate Setup | Card | NWV Consolidate Setup | Cấu hình tổng thể |
| 77011 Get IC Inventory API | API | Item Ledger Entry | Endpoint cung cấp dữ liệu IC inventory |
| 77012 Get IC Inv. Parameters | StandardDialog | — | Dialog tham số To Date + dimension |
| 77013 Currency Factor Selector | StandardDialog | Integer (temp) | Chọn/tính tỷ giá quy đổi BU |

**Page Extensions:**

| Object | Extend | Bổ sung |
|---|---|---|
| Pag-Ext 77000 | General Journal | Action **Import from Excel** |
| Pag-Ext 77001 | Business Unit Card | Group **API Authentication** (Tenant/Client ID, Secret, Redirect URL) |
| Pag-Ext 77002 | User Setup | Field `NWV Mod Elim` |
| Pag-Ext 77003 | Setup Business Unit Currency | Field EnquityRate/CompositeRate (OnValidate/OnDrillDown ghi vào Rate Buffer) |
| Pag-Ext 77004 | Consolidate Wizard | Field read-only `NWV Equity Rate`, `NWV Composite Rate` |

---

## 7. Tích hợp dữ liệu

### 7.1 API Get IC Inventory (Page 77011)
API `NWV/NWVCons/v1.0` (EntitySet `consGetICs`) truy vấn Item Ledger Entry (ép Entry Type = Purchase), tính gộp giá trị tồn từ Value Entry, unit cost, UPI amount, consolidated value, và map IC Partner/Entity theo dimension đã resolve từ GL Setup. Page 77006 gọi API theo từng BU (OAuth), parse JSON `value[]` và insert vào bảng 77008.

### 7.2 XmlPort 77000 — NWV Import Gen Journal Line
- Direction Both, VariableText, TAB, UTF-8, không request page.
- Header (dòng đầu) map cột động sang field Gen. Journal Line hoặc dimension code.
- `checkGenJLine` cấp Line No. (+10000); `insertGenJLine` build Dimension Set ID mới; `validateDocumentBalance` chặn commit nếu tổng Amount theo Document No. ≠ 0.

### 7.3 XmlPort 77001 — NWV Import IC Inv. Valuation
- Direction Import, VariableText, TAB, UTF-8.
- Bắt buộc cấu hình `IC Valuation Import Nos.`; `GenerateImportEntryNo` sinh số từ No. Series + prefix `EXT`.
- `MapHeadings` map header → FieldRef (báo lỗi nếu cột không map được); `PopulateAndInsert` gán dữ liệu theo kiểu field.

---

## 8. Enums

| Enum | Giá trị |
|---|---|
| 77000 NWV Consolidation Method | Holding, Proportional, Subsidiary |
| 77001 NWV Investment Status | Open, Release |
| 77002 NWV Elimination Diff. | Skip, Post to Account |
| 77003 NWV UPI Calculation | Item, Item Category |
| 77004 NWV Cons. Trans. Method | Standard, Custom |
| 77005 NWV Cons. Rate Type | Equity Rate, Composite Rate (Extensible=false) |

---

## 9. Phân quyền (PermissionSet 77000 — NWV CONSOLIDATION)

- **Assignable = true.**
- Quyền `RIMD` + `X` trên toàn bộ 11 bảng nghiệp vụ (Owner Ship, Consol Invt. Posting Grp., Consolidate Setup, Elim Dest/Source Dim, Elimination Entry, Elimination Rule/Line, IC Inv. Valuation UPI, Investment, Temp Table).
- Quyền execute (`X`): Report 77000, Codeunit 77000, XmlPort 77000, và các Page nghiệp vụ.

> **Điểm cần lưu ý:** PermissionSet hiện **chưa khai báo execute cho XmlPort 77001** (NWV Import IC Inv. Valuation) và một số object mới (Codeunit 77001/77002, Table 77011, Page 77011–77013). Nên rà soát bổ sung.

---

## 10. Ghi chú kỹ thuật & khuyến nghị

1. **Cloud-readiness:** XmlPort 77000 có một số nhánh cũ (BLOB/Record Link) bị chặn OnCloud — cần kiểm tra khi triển khai SaaS.
2. **Table 77007 (Elim Dest Dim) OnInsert:** dòng `eliminationRuleLine.Get("EL Code", "EL Code")` truyền `EL Code` hai lần — nhiều khả năng tham số thứ hai phải là `EL Line No.` (cần xác nhận/sửa).
3. **Affix:** toàn bộ object dùng tiền tố `NWV` — cần đối chiếu affix đã đăng ký với Microsoft trước khi submit AppSource.
4. **`Dimension Value Filter`:** là dãy giá trị động; logic elimination đã hỗ trợ, nhưng cần đảm bảo dữ liệu nhập đúng cú pháp filter BC.
5. **PermissionSet:** bổ sung các object còn thiếu (mục 9).
6. **Caption/XLIFF:** nhiều caption đặt tên trùng/nhầm trong Table 77010 (buffer) — không ảnh hưởng nghiệp vụ nhưng nên chuẩn hóa.

---

*Tài liệu được sinh tự động từ mã nguồn AL của solution. Cập nhật lần cuối theo version app 27.0.260910.1.*
