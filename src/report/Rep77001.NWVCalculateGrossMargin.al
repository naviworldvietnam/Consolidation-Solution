report 77001 "NWV Calculate Gross Margin"
{
    Caption = 'NWV Calculate Gross Margin';
    ApplicationArea = All;
    ProcessingOnly = true;
    dataset
    {

    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                    field(gYear; gYear)
                    {
                        Caption = 'Year';
                        ApplicationArea = All;
                    }
                    field(gMonth; gMonth)
                    {
                        Caption = 'Month';
                        ApplicationArea = All;
                    }
                    field(gBU; gBU)
                    {
                        Caption = 'Bussiness Unit';
                        ApplicationArea = All;
                        ToolTip = 'Specifies the Business Unit codes to calculate. Select multiple units using the lookup or enter codes separated by |. Leave blank to include all Business Units.';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            BusinessUnit: Record "Business Unit";
                            FilterBusinessUnit: Record "Business Unit";
                            BusinessUnitList: Page "Business Unit List";
                            SelectedFilter: Text;
                        begin
                            BusinessUnitList.LookupMode(true);
                            if BusinessUnitList.RunModal() <> Action::LookupOK then
                                exit(false);
                            BusinessUnitList.SetSelectionFilter(BusinessUnit);
                            BusinessUnit.SetLoadFields(Code);
                            if BusinessUnit.FindSet() then
                                repeat
                                    FilterBusinessUnit.SetRange(Code, BusinessUnit.Code);
                                    if SelectedFilter <> '' then
                                        SelectedFilter += '|';
                                    SelectedFilter += FilterBusinessUnit.GetFilter(Code);
                                until BusinessUnit.Next() = 0;
                            Text := SelectedFilter;
                            exit(true);
                        end;
                    }
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }

    trigger OnPreReport()
    begin
        CalculateGrossAmout();
    end;

    var
        gYear, gMonth : Integer;
        gBU: Text;
        InvalidPeriodErr: Label 'Specify a year from 1 to 9999 and a month from 1 to 12.';
        NoMatchingBusinessUnitErr: Label 'No Business Unit matches the filter %1.', Comment = '%1 = Business Unit filter';
        CalculatedMsg: Label '%1 gross margin group(s) were calculated.', Comment = '%1 = Number of groups';
        PostingDateErr: Label 'The selected month is outside your allowed posting dates.';

    local procedure CalculateGrossAmout()
    var
        BusinessUnit: Record "Business Unit";
        ConsolSetup: Record "NWV Consolidate Setup";
        UserSetup: Record "User Setup";
        TempGrossMargin: Record "NWV Consol Gross Margin" temporary;
        StartDate: Date;
        EndDate: Date;
        GroupCount: Integer;
    begin
        if (gYear < 1) or (gYear > 9999) or (gMonth < 1) or (gMonth > 12) then
            Error(InvalidPeriodErr);
        if gBU <> '' then begin
            BusinessUnit.SetFilter(Code, gBU);
            if BusinessUnit.IsEmpty() then
                Error(NoMatchingBusinessUnitErr, gBU);
        end;
        ConsolSetup.Get();
        ConsolSetup.TestField("IC Revenue");
        ConsolSetup.TestField("IC COGS");
        StartDate := DMY2Date(1, gMonth, gYear);
        EndDate := CalcDate('<CM>', StartDate);
        if UserSetup.Get(UserId()) then
            if ((UserSetup."Allow Posting From" <> 0D) and (StartDate < UserSetup."Allow Posting From")) or
               ((UserSetup."Allow Posting To" <> 0D) and (EndDate > UserSetup."Allow Posting To"))
            then
                Error(PostingDateErr);

        GetGLEntryGroups(ConsolSetup, StartDate, EndDate, TempGrossMargin);
        if TempGrossMargin.FindSet() then
            repeat
                SaveGrossMargin(TempGrossMargin, ConsolSetup, StartDate, EndDate);
                GroupCount += 1;
            until TempGrossMargin.Next() = 0;
        Message(CalculatedMsg, GroupCount);
    end;

    local procedure GetGLEntryGroups(ConsolSetup: Record "NWV Consolidate Setup"; StartDate: Date; EndDate: Date; var TempGrossMargin: Record "NWV Consol Gross Margin" temporary)
    var
        GLEntry: Record "G/L Entry";
        AccountFilters: List of [Text];
        AccountFilter: Text;
        GroupNo: Integer;
    begin
        GLEntry.SetLoadFields("Global Dimension 1 Code", "Business Unit Code", "Global Dimension 2 Code");
        GLEntry.SetRange("Posting Date", StartDate, EndDate);
        GLEntry.SetFilter("Business Unit Code", gBU);

        AccountFilters.Add(ConsolSetup."IC Revenue");
        AccountFilters.Add(ConsolSetup."IC COGS");
        foreach AccountFilter in AccountFilters do begin
            GLEntry.SetFilter("G/L Account No.", AccountFilter);
            if GLEntry.FindSet(false) then
                repeat
                    AddGLEntryGroup(GLEntry, GLEntry."Global Dimension 1 Code", ConsolSetup, TempGrossMargin, GroupNo);
                until GLEntry.Next() = 0;
        end;
        TempGrossMargin.Reset();
    end;

    local procedure AddGLEntryGroup(GLEntry: Record "G/L Entry"; BusinessUnitCode: Code[20]; ConsolSetup: Record "NWV Consolidate Setup"; var TempGrossMargin: Record "NWV Consol Gross Margin" temporary; var GroupNo: Integer)
    var
        ICPartnerCode: Code[20];
        ProductCategory: Code[20];
    begin
        ICPartnerCode := GLEntry."Business Unit Code";
        if ConsolSetup."NWV UPI Calculation" <> ConsolSetup."NWV UPI Calculation"::"IC Partner" then
            ProductCategory := GLEntry."Global Dimension 2 Code";
        TempGrossMargin.Reset();
        TempGrossMargin.SetRange("Business Unit Code", BusinessUnitCode);
        TempGrossMargin.SetRange("IC Partner Code", ICPartnerCode);
        TempGrossMargin.SetRange("Product Category", ProductCategory);
        if not TempGrossMargin.IsEmpty() then
            exit;
        GroupNo += 1;
        TempGrossMargin.Init();
        TempGrossMargin."Entry No." := Format(GroupNo);
        TempGrossMargin.Year := gYear;
        TempGrossMargin.Month := gMonth;
        TempGrossMargin."Business Unit Code" := BusinessUnitCode;
        TempGrossMargin."IC Partner Code" := ICPartnerCode;
        TempGrossMargin."Product Category" := ProductCategory;
        TempGrossMargin.Insert();
    end;

    local procedure SaveGrossMargin(Group: Record "NWV Consol Gross Margin"; ConsolSetup: Record "NWV Consolidate Setup"; StartDate: Date; EndDate: Date)
    var
        GrossMargin: Record "NWV Consol Gross Margin";
        ExistingEntry: Record "NWV Consol Gross Margin";
        GLEntry: Record "G/L Entry";
        EntryNo: Integer;
        IsNew: Boolean;

    begin
        GrossMargin.LockTable();
        GrossMargin.SetRange(Year, Group.Year);
        GrossMargin.SetRange(Month, Group.Month);
        GrossMargin.SetRange("Business Unit Code", Group."Business Unit Code");
        GrossMargin.SetRange("IC Partner Code", Group."IC Partner Code");
        GrossMargin.SetRange("Product Category", Group."Product Category");
        IsNew := not GrossMargin.FindFirst();
        if IsNew then begin
            GrossMargin := Group;
            repeat
                EntryNo += 1;
                GrossMargin."Entry No." := Format(EntryNo);
            until not ExistingEntry.Get(GrossMargin."Entry No.");
        end;
        if ConsolSetup."NWV GM Calculation Type" = ConsolSetup."NWV GM Calculation Type"::"Month to Date" then
            GLEntry.SetRange("Posting Date", StartDate, EndDate)
        else
            GLEntry.SetFilter("Posting Date", '..%1', EndDate);
        GLEntry.SetRange("Global Dimension 1 Code", Group."Business Unit Code");
        GLEntry.SetRange("Business Unit Code", Group."IC Partner Code");
        if ConsolSetup."NWV UPI Calculation" <> ConsolSetup."NWV UPI Calculation"::"IC Partner" then
            GLEntry.SetRange("Global Dimension 2 Code", Group."Product Category");
        GLEntry.SetFilter("G/L Account No.", ConsolSetup."IC Revenue");
        GLEntry.CalcSums(Amount);
        GrossMargin."Revenue (LCY)" := Abs(GLEntry.Amount);
        GLEntry.SetFilter("G/L Account No.", ConsolSetup."IC COGS");
        GLEntry.CalcSums(Amount);
        GrossMargin."COGS (LCY)" := GLEntry.Amount;
        GrossMargin."% GM" := 0;
        if GrossMargin."Revenue (LCY)" <> 0 then
            GrossMargin."% GM" :=
                Round((GrossMargin."Revenue (LCY)" - GrossMargin."COGS (LCY)") / GrossMargin."Revenue (LCY)" * 100, 0.01);
        if IsNew then
            GrossMargin.Insert(true)
        else
            GrossMargin.Modify(true);
    end;

}
