report 77000 "NWV Calculate Elimination"
{
    Caption = 'Calculate Elimination';
    ApplicationArea = All;
    UsageCategory = Tasks;
    ProcessingOnly = true;

    dataset
    {
        dataitem("NWV Elimination Rule"; "NWV Elimination Rule")
        {
            trigger OnAfterGetRecord()
            begin
                if not PrepareRuleForRun("NWV Elimination Rule") then
                    CurrReport.Skip();

                if "NWV Elimination Rule".UPI then
                    if ConsoSetup."NWV UPI Calculation" = ConsoSetup."NWV UPI Calculation"::Item then
                        RunCalculationUPI("NWV Elimination Rule")
                    else
                        RunCalculationUPINotItem("NWV Elimination Rule")
                else
                    RunCalculationWOUPI("NWV Elimination Rule");
            end;

            trigger OnPreDataItem()
            begin
                CreatedEntryCount := 0;

                if EliminationRuleFilter <> '' then
                    SetFilter(Code, EliminationRuleFilter);
                SetRange(Active, true);
                SetFilter("Effective Date", '..%1', PostingDate);
                SetFilter("Expiration Date", '%1|%2..', 0D, PostingDate);
                ConsoSetup.Get();
            end;

            trigger OnPostDataItem()
            begin
                Message(EntriesCreatedMsg, CreatedEntryCount);
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(PostingDate; PostingDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Posting Date';
                        ShowMandatory = true;
                    }
                    field(BusinessUnitFilter; BusinessUnitFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Filter: Business Units';
                    }
                    field(EliminationRuleFilter; EliminationRuleFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Filter: Elimination Rule';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        if PostingDate = 0D then
            Error(PostingDateRequiredErr);
    end;

    var
        PostingDate: Date;
        BusinessUnitFilter: Code[250];
        EliminationRuleFilter: Code[250];
        CreatedEntryCount: Integer;
        PostingDateRequiredErr: Label 'Posting Date is required.';
        EntriesCreatedMsg: Label '%1 elimination entries were created.';
        DeleteConfirmQst: Label 'All related elimination entries will be deleted. Do you want to proceed?';
        RecalculateNotAllowedErr: Label 'Elimination entries already exist. Recalculation is not allowed.';
        PostingDateNotAllowedErr: Label 'You are not allowed to post on %1.';

    local procedure RunCalculationUPI(CurrentRule: Record "NWV Elimination Rule")
    var
        EliminationRuleLine: Record "NWV Elimination Rule Line";
        ICInventoryValuationUPI: Record "NWV IC Inv. Valuation UPI";
        EliminationEntry: Record "NWV Elimination Entry";
        DataTemp: Record "NWV Temp Table" Temporary;
        PeriodStartDate: Date;
        AmountToEliminate: Decimal;
        EntryNo: Integer;
        lRec_ConsSetup: Record "NWV Consolidate Setup";
    begin
        // PeriodStartDate := GetPeriodStartDate(PostingDate, CurrentRule."Calculation Period");
        PeriodStartDate := ValidateDate(PostingDate, CurrentRule."Calculation Period");
        lRec_ConsSetup.Get();

        InsertUPIValuation(PeriodStartDate, PostingDate);


        ICInventoryValuationUPI.SetFilter("Posting Date", '%1|%2', PostingDate, calcDate('<+1D>', PostingDate));
        IF ICInventoryValuationUPI.FindSet()
        Then
            Repeat
                DataTemp.SetRange(Code_1, ICInventoryValuationUPI."Inventory G/L Account");
                dataTemp.SetRange(Code_2, ICInventoryValuationUPI."IC Partner Code");
                dataTemp.SetRange(Code_3, ICInventoryValuationUPI."Business Unit Code");
                dataTemp.SetRange(Date_1, ICInventoryValuationUPI."Posting Date");
                if not DataTemp.FindFirst() then begin
                    DataTemp.Init();
                    TempNo += 1;
                    DataTemp."No." := TempNo;
                    dataTemp.Code_1 := ICInventoryValuationUPI."Inventory G/L Account";
                    dataTemp.Code_2 := ICInventoryValuationUPI."IC Partner Code";
                    dataTemp.Code_3 := ICInventoryValuationUPI."Business Unit Code";
                    dataTemp.Date_1 := ICInventoryValuationUPI."Posting Date";
                    dataTemp.Decimal_1 := ICInventoryValuationUPI."UPI Amount";
                    DataTemp.Insert();
                end else begin
                    DataTemp.Decimal_1 += ICInventoryValuationUPI."UPI Amount";
                    DataTemp.Modify();
                end;
            Until ICInventoryValuationUPI.Next() = 0;

        DataTemp.Reset();
        if DataTemp.FindSet() then
            repeat
                EliminationRuleLine.Reset();
                EliminationRuleLine.SetRange("EL Code", CurrentRule.Code);
                if EliminationRuleLine.FindSet() then
                    repeat
                        if AccountMatchesFilter(EliminationRuleLine."Source Account", DataTemp.Code_1) or
                           (EliminationRuleLine."Destination Account" = DataTemp.Code_1)
                        then begin
                            if EliminationRuleLine."Account Specification" = EliminationRuleLine."Account Specification"::Source then
                                EliminationRuleLine."Source Account" := CopyStr(DataTemp.Code_1, 1, MaxStrLen(EliminationRuleLine."Source Account"));
                            AmountToEliminate := ApplyPostingSign(EliminationRuleLine, DataTemp.Decimal_1);
                            case EliminationRuleLine."Elimination Method" of
                                "Elinimation Method"::"Positive Balance":
                                    begin
                                        if AmountToEliminate > 0 then
                                            EntryNo := InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate, 0,
                                                CopyStr(DataTemp.Code_3, 1, 20), DataTemp.Date_1, CopyStr(DataTemp.Code_2, 1, 20),
                                                false, '', EliminationEntry);
                                    end;
                                "Elinimation Method"::"Negative Balance":
                                    begin
                                        if AmountToEliminate < 0 then begin
                                            EntryNo := InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate, 0,
                                                CopyStr(DataTemp.Code_3, 1, 20), DataTemp.Date_1, CopyStr(DataTemp.Code_2, 1, 20),
                                                false, '', EliminationEntry);
                                        end;
                                    end;
                                else begin
                                    if AmountToEliminate <> 0 then begin
                                        EntryNo := InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate, 0,
                                            CopyStr(DataTemp.Code_3, 1, 20), DataTemp.Date_1, CopyStr(DataTemp.Code_2, 1, 20),
                                            false, '', EliminationEntry);
                                    end;
                                end;
                            end;
                            EliminationEntry.Get(EntryNo);
                            InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry);
                        end
                    until EliminationRuleLine.Next() = 0;
            until DataTemp.Next() = 0;
    end;

    local procedure RunCalculationUPINotItem(CurrentRule: Record "NWV Elimination Rule")
    var
        EliminationRuleLine: Record "NWV Elimination Rule Line";
        ICInventoryValuationUPI: Record "NWV IC Inv. Valuation UPI";
        EliminationEntry: Record "NWV Elimination Entry";
        DataTemp: Record "NWV Temp Table" Temporary;
        PeriodStartDate: Date;
        AmountToEliminate: Decimal;
        EntryNo: Integer;
        lRec_ConsSetup: Record "NWV Consolidate Setup";
        SourceDim: Record "NWV Elim Source Dim";
    begin
        PeriodStartDate := ValidateDate(PostingDate, CurrentRule."Calculation Period");
        EliminationRuleLine.SetRange("EL Code", CurrentRule.Code);
        if EliminationRuleLine.FindSet() then
            repeat
                DataTemp.DeleteAll();
                ICInventoryValuationUPI.SetFilter("Posting Date", '%1..%2', PeriodStartDate, PostingDate);
                ICInventoryValuationUPI.SetFilter("Consol-Inventory G/L Account", EliminationRuleLine."Source Account");
                SourceDim.SetRange("EL Code", EliminationRuleLine."EL Code");
                SourceDim.SetRange("EL Line No.", EliminationRuleLine."EL Line No.");
                if SourceDim.FindSet() then
                    repeat
                        if SourceDim."Dimension Code" = 'ENTITY' then
                            ICInventoryValuationUPI.SetFilter(Entity, SourceDim."Dimension Value Filter");
                        if SourceDim."Dimension Code" = 'IG-PARTNER' then
                            ICInventoryValuationUPI.SetFilter("IC Partner Code", SourceDim."Dimension Value Filter");
                    until SourceDim.Next() = 0;

                IF ICInventoryValuationUPI.FindSet()
                Then
                    Repeat
                        if EliminationRuleLine."Account Specification" = EliminationRuleLine."Account Specification"::Source then
                            DataTemp.SetRange(Code_1, ICInventoryValuationUPI."Consol-Inventory G/L Account")
                        else
                            DataTemp.SetRange(Code_1, EliminationRuleLine."Destination Account");
                        dataTemp.SetRange(Code_2, ICInventoryValuationUPI."IC Partner Code");
                        dataTemp.SetRange(Code_3, ICInventoryValuationUPI.Entity);
                        // dataTemp.SetRange(Date_1, ICInventoryValuationUPI."Posting Date");
                        if not DataTemp.FindFirst() then begin
                            DataTemp.Init();
                            TempNo += 1;
                            DataTemp."No." := TempNo;
                            if EliminationRuleLine."Account Specification" = EliminationRuleLine."Account Specification"::Source then
                                dataTemp.Code_1 := ICInventoryValuationUPI."Consol-Inventory G/L Account"
                            else
                                dataTemp.Code_1 := EliminationRuleLine."Destination Account";
                            dataTemp.Code_2 := ICInventoryValuationUPI."IC Partner Code";
                            dataTemp.Code_3 := ICInventoryValuationUPI.Entity;
                            dataTemp.Date_1 := PostingDate; //Ngày chạy consol
                            dataTemp.Decimal_1 := ICInventoryValuationUPI."UPI Amount";
                            DataTemp.Insert();
                        end else begin
                            DataTemp.Decimal_1 += ICInventoryValuationUPI."UPI Amount";
                            DataTemp.Modify();
                        end;
                    Until ICInventoryValuationUPI.Next() = 0;

                DataTemp.Reset();
                if DataTemp.FindSet() then
                    repeat
                        AmountToEliminate := DataTemp.Decimal_1;
                        case EliminationRuleLine."Elimination Method" of
                            "Elinimation Method"::"Positive Balance":
                                begin
                                    if AmountToEliminate > 0 then
                                        EntryNo := InsertEliminationEntryFromUPI(CurrentRule, EliminationRuleLine, AmountToEliminate, 0,
                                            CopyStr(DataTemp.Code_3, 1, 20), DataTemp.Date_1, CopyStr(DataTemp.Code_2, 1, 20),
                                            false, dataTemp.Code_1, EliminationEntry);
                                end;
                            "Elinimation Method"::"Negative Balance":
                                begin
                                    if AmountToEliminate < 0 then
                                        EntryNo := InsertEliminationEntryFromUPI(CurrentRule, EliminationRuleLine, AmountToEliminate, 0,
                                                CopyStr(DataTemp.Code_3, 1, 20), DataTemp.Date_1, CopyStr(DataTemp.Code_2, 1, 20),
                                                false, dataTemp.Code_1, EliminationEntry);
                                end;
                            else begin
                                if AmountToEliminate <> 0 then
                                    EntryNo := InsertEliminationEntryFromUPI(CurrentRule, EliminationRuleLine, AmountToEliminate, 0,
                                            CopyStr(DataTemp.Code_3, 1, 20), DataTemp.Date_1, CopyStr(DataTemp.Code_2, 1, 20),
                                            false, dataTemp.Code_1, EliminationEntry);
                            end;
                        end;

                        EliminationEntry.Get(EntryNo);
                        InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry);
                        //Reverse
                        EntryNo := InsertEliminationEntryFromUPI(CurrentRule, EliminationRuleLine, AmountToEliminate * -1, 0,
                             CopyStr(DataTemp.Code_3, 1, 20), calcDate('<+1D>', DataTemp.Date_1), CopyStr(DataTemp.Code_2, 1, 20),
                             true, dataTemp.Code_1, EliminationEntry);
                        //Reverse +
                        EliminationEntry.Get(EntryNo);
                        InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry);
                    until DataTemp.Next() = 0;
            until EliminationRuleLine.Next() = 0;
    end;

    local procedure RunCalculationWOUPI(CurrentRule: Record "NWV Elimination Rule")
    var
        EliminationRuleLine: Record "NWV Elimination Rule Line";
        EliminationEntry: Record "NWV Elimination Entry";
        SourceDim: Record "NWV Elim Source Dim";
        EliminationEntry2: Record "NWV Elimination Entry";
        PeriodStartDate: Date;
        AmountToEliminate: Decimal;
        ListOfEliEntryNo: List of [Integer];
        EntryNo: Integer;
        AdditionalEntryNo: Integer;
        SourceDimSetID: Integer;
        SwappedDimSetID: Integer;
        TempGLAccount: Record "NWV GL Account Temp" temporary;
        OrgDimCode1, OrgDimCode2 : code[20];
        DimMgt: Codeunit DimensionManagement;
        GlobalDimension1Code, GlobalDimension2Code : Code[20];
        GroupMatchTotal: Decimal;
        SumMatchAmount: Decimal;
        lRec_UPIData: Record "NWV IC Inv. Valuation UPI";
    begin
        // PeriodStartDate := GetPeriodStartDate(PostingDate, CurrentRule."Calculation Period");
        PeriodStartDate := ValidateDate(PostingDate, CurrentRule."Calculation Period");

        EliminationRuleLine.Reset();
        EliminationRuleLine.SetRange("EL Code", CurrentRule.Code);

        if EliminationRuleLine.FindSet() then
            repeat
                Clear(AmountToEliminate);
                //Nếu giá trị “Use IC Inventory Actual Cost” = No 
                if EliminationRuleLine."Use IC Inv. Actual Cost" then begin
                    SourceDim.Reset();
                    SourceDim.SetRange("EL Code", EliminationRuleLine."EL Code");
                    SourceDim.SetRange("EL Line No.", EliminationRuleLine."EL Line No.");
                    IF SourceDim.FindFirst() then begin
                        GetSourceDimSetID_GLAccountList(EliminationRuleLine, TempGLAccount);
                        if TempGLAccount.FindSet() then
                            repeat
                                // EliminationRuleLine."Source Account" := TempGLAccount."No.";
                                // AmountToEliminate := CalculateAmountBySourceDimensions(EliminationRuleLine, PeriodStartDate, PostingDate, TempGLAccount."Dimension Set ID");                            
                                AmountToEliminate := CalculateAmountBySourceDimensionsID(EliminationRuleLine, PeriodStartDate, PostingDate, TempGLAccount."Dimension Set ID", TempGLAccount."No.");
                                case EliminationRuleLine."Elimination Method" of
                                    "Elinimation Method"::"Positive Balance":
                                        begin
                                            if AmountToEliminate > 0 then
                                                // ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate, 0, GetSingleBusinessUnitCode(), PostingDate, SourceDim."Dimension Value Code", false));
                                                ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate,
                                                TempGLAccount."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                                SourceDim."Dimension Value Code", false, TempGLAccount."No.", EliminationEntry));
                                        end;
                                    "Elinimation Method"::"Negative Balance":
                                        begin
                                            if AmountToEliminate < 0 then
                                                // ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate, 0, GetSingleBusinessUnitCode(), PostingDate, SourceDim."Dimension Value Code", false));
                                                ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate,
                                                TempGLAccount."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                                SourceDim."Dimension Value Code", false, TempGLAccount."No.", EliminationEntry));
                                        end;
                                    else begin
                                        if AmountToEliminate <> 0 then
                                            // ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate, 0, GetSingleBusinessUnitCode(), PostingDate, SourceDim."Dimension Value Code", false));
                                                ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate,
                                                TempGLAccount."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                                SourceDim."Dimension Value Code", false, TempGLAccount."No.", EliminationEntry));
                                    end;
                                end;
                            until TempGLAccount.Next() = 0;
                    end;
                    //Nếu giá trị “Use IC Inventory Actual Cost” = No +
                end
                else begin
                    //Nếu giá trị “Use IC Inventory Actual Cost” = yes
                    TempGLAccount.DeleteAll();
                    GetSourceDimSetID_GLAccountList(EliminationRuleLine, TempGLAccount);
                    if TempGLAccount.FindSet() then begin

                    end;
                    lRec_UPIData.Reset();
                    lRec_UPIData.SetRange("Entry Type", 'Purchase');
                    lRec_UPIData.SetFilter("Consol-Inventory G/L Account", EliminationRuleLine."Source Account");
                    lRec_UPIData.CalcSums("Cost Amount (Actual)");
                    AmountToEliminate := lRec_UPIData."Cost Amount (Actual)";
                    case EliminationRuleLine."Elimination Method" of
                        "Elinimation Method"::"Positive Balance":
                            begin
                                if AmountToEliminate > 0 then
                                    ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate,
                                    TempGLAccount."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                    SourceDim."Dimension Value Code", false, TempGLAccount."No.", EliminationEntry));
                            end;
                        "Elinimation Method"::"Negative Balance":
                            begin
                                if AmountToEliminate < 0 then
                                    ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate,
                                    TempGLAccount."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                    SourceDim."Dimension Value Code", false, TempGLAccount."No.", EliminationEntry));
                            end;
                        else begin
                            if AmountToEliminate <> 0 then
                                ListOfEliEntryNo.Add(InsertEliminationEntry(CurrentRule, EliminationRuleLine, AmountToEliminate,
                                TempGLAccount."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                SourceDim."Dimension Value Code", false, TempGLAccount."No.", EliminationEntry));
                        end;

                    end;
                    //Nếu giá trị “Use IC Inventory Actual Cost” = yes
                end;
            until EliminationRuleLine.Next() = 0;
        // Calculate and update Group Total by EL Code, EL Line No., Dimension 1 Code, Dimension 2 Code.
        Foreach EntryNo in ListOfEliEntryNo do begin
            EliminationEntry.Get(EntryNo);
            EliminationEntry.Validate("Group Total",
                CaclGroupTotalAmount(
                    EliminationEntry."Elimination Code",
                    EliminationEntry."Elimination Line No.",
                    EliminationEntry."Dimension 1 Code",
                    EliminationEntry."Dimension 2 Code"));
            EliminationEntry.Modify();
        end;
        //Xử lý change dimension value lần 1
        Foreach EntryNo in ListOfEliEntryNo do Begin
            EliminationEntry.Get(EntryNo);
            Clear(OrgDimCode1);
            Clear(OrgDimCode2);
            if EliminationEntry."Matching Pair Line No." <> 0 then begin
                OrgDimCode1 := EliminationEntry."Dimension 1 Code";
                OrgDimCode2 := EliminationEntry."Dimension 2 Code";
                EliminationEntry."Dimension 1 Code" := OrgDimCode2;
                EliminationEntry."Dimension 2 Code" := OrgDimCode1;
                EliminationEntry.Modify();
            end;
            // Found swapped counterpart entry.            
        end;
        // // Update Group Match Total = minimum Group Total by Elimination Code.
        Foreach EntryNo in ListOfEliEntryNo do begin
            EliminationEntry.Get(EntryNo);
            EliminationEntry2.Reset();
            Clear(GroupMatchTotal);
            GroupMatchTotal := GetMinGroupTotalByElCode(EliminationEntry."Elimination Code", EliminationEntry."Dimension 1 Code", EliminationEntry."Dimension 2 Code");
            if EliminationEntry."Matching Pair Line No." <> 0 then begin
                EliminationEntry2.SetRange("Elimination Code", EliminationEntry."Elimination Code");
                EliminationEntry2.SetRange("Elimination Line No.", EliminationEntry."Matching Pair Line No.");
                EliminationEntry2.SetRange("Dimension 1 Code", EliminationEntry."Dimension 1 Code");
                EliminationEntry2.SetRange("Dimension 2 Code", EliminationEntry."Dimension 2 Code");
                if EliminationEntry2.IsEmpty then
                    GroupMatchTotal := 0;
            end else begin
                EliminationEntry2.Reset();
                EliminationEntry2.SetRange("Elimination Code", EliminationEntry."Elimination Code");
                EliminationEntry2.SetRange("Matching Pair Line No.", EliminationEntry."Elimination Line No.");
                EliminationEntry2.SetRange("Dimension 1 Code", EliminationEntry."Dimension 1 Code");
                EliminationEntry2.SetRange("Dimension 2 Code", EliminationEntry."Dimension 2 Code");
                if EliminationEntry2.IsEmpty then
                    GroupMatchTotal := 0;
            end;

            EliminationEntry.Validate("Group Match Total", GroupMatchTotal);
            EliminationEntry.Modify();
        end;

        //Xử lý change dimension value lần 2
        Foreach EntryNo in ListOfEliEntryNo do Begin
            EliminationEntry.Get(EntryNo);
            Clear(OrgDimCode1);
            Clear(OrgDimCode2);
            if EliminationEntry."Matching Pair Line No." <> 0 then begin
                OrgDimCode1 := EliminationEntry."Dimension 1 Code";
                OrgDimCode2 := EliminationEntry."Dimension 2 Code";
                EliminationEntry."Dimension 1 Code" := OrgDimCode2;
                EliminationEntry."Dimension 2 Code" := OrgDimCode1;
                EliminationEntry.Modify();
            end;
            // Found swapped counterpart entry.            
        end;

        //Xử lý change dimension value lần 2 +

        Foreach EntryNo in ListOfEliEntryNo do begin
            EliminationEntry2.Reset();
            clear(SumMatchAmount);
            EliminationEntry.Get(EntryNo);
            EliminationEntry2.SetRange("Elimination Code", EliminationEntry."Elimination Code");
            // EliminationEntry2.SetFilter("Entry No.", EliminationEntry."Entry No." - 1);
            EliminationEntry2.SetFilter("Entry No.", '<%1', EliminationEntry."Entry No.");
            EliminationEntry2.SetRange("Dimension 1 Code", EliminationEntry."Dimension 1 Code");
            EliminationEntry2.SetRange("Dimension 2 Code", EliminationEntry."Dimension 2 Code");
            EliminationEntry2.CalcSums("Match Amount");
            SumMatchAmount := EliminationEntry2."Match Amount";
            if EliminationEntry2.FindSet() then
                // EliminationEntry.Validate("Group Match Rem. Amt.", EliminationEntry2."Group Match Rem. Amt." - EliminationEntry2."Match Amount");
                EliminationEntry.Validate("Group Match Rem. Amt.", EliminationEntry."Group Match Total" - SumMatchAmount)
            else
                EliminationEntry.Validate("Group Match Rem. Amt.", EliminationEntry."Group Match Total");

            if ABS(EliminationEntry."Group Match Rem. Amt.") < ABS(EliminationEntry."Orginal Amount") then
                EliminationEntry.Validate("Match Amount", ABS(EliminationEntry."Group Match Rem. Amt."))
            else
                EliminationEntry.Validate("Match Amount", ABS(EliminationEntry."Orginal Amount"));

            EliminationEntry.Validate("Residual Amount", ABS(EliminationEntry."Orginal Amount") - EliminationEntry."Match Amount");
            EliminationEntry.Modify();
            //Insert Line Difference Match Amount
            Clear(AdditionalEntryNo);
            if (EliminationEntry."Residual Amount" <> 0) and (EliminationEntry."Match Amount" <> 0) then begin
                AdditionalEntryNo := InsertEliminationEntry(CurrentRule, EliminationRuleLine,
                                EliminationEntry."Residual Amount",
                                EliminationEntry."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
                                SourceDim."Dimension Value Code", true, EliminationEntry."G/L Account", EliminationEntry);
            end;
            //Insert Line Difference Match Amount +

            //Calculated Amount
            EliminationEntry.Get(EntryNo);
            if EliminationEntry."Match Amount" <> 0 then begin
                EliminationEntry.Validate("EL Calculated Amount",
                    ApplyPostingSign(EliminationRuleLine, (ABS(EliminationEntry."Orginal Amount") / EliminationEntry."Orginal Amount") * EliminationEntry."Match Amount"));
            end
            else begin
                EliminationEntry.Validate("EL Calculated Amount",
                    ApplyPostingSign(EliminationRuleLine, (ABS(EliminationEntry."Orginal Amount") / EliminationEntry."Orginal Amount") * EliminationEntry."Residual Amount"));
            end;
            EliminationEntry.Validate("EL Calculated Amount (LCY)", EliminationEntry."EL Calculated Amount");
            EliminationEntry.Modify();
            //Calculated Amount +

            InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry);
            IF AdditionalEntryNo <> 0 then Begin
                EliminationEntry2.Get(AdditionalEntryNo);
                InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry2);
            End;
        end;


        // Xử lý cặp parent - bu(cty mẹ, công ty thành viên)
        // Foreach EntryNo in ListOfEliEntryNo do Begin
        //     AdditionalEntryNo := 0;
        //     EliminationEntry.Get(EntryNo);
        //     EliminationEntry2.Reset();
        //     EliminationEntry2.SetRange("Posting Date", EliminationEntry."Posting Date");
        //     EliminationEntry2.SetRange("Elimination Code", EliminationEntry."Elimination Code");
        //     EliminationEntry2.SetRange("Matching Pair Line No.", EliminationEntry."Elimination Line No.");
        //     EliminationEntry2.SetRange("Dimension 1 Code", EliminationEntry."Dimension 1 Code");
        //     EliminationEntry2.SetRange("Dimension 2 Code", EliminationEntry."Dimension 2 Code");
        //     if (EliminationEntry2.FindFirst()) Then Begin
        //         IF ABS(EliminationEntry."EL Calculated Amount") > ABS(EliminationEntry2."EL Calculated Amount") then Begin
        //             AdditionalEntryNo := InsertEliminationEntry(CurrentRule, EliminationRuleLine,
        //                         EliminationEntry."EL Calculated Amount" + EliminationEntry2."EL Calculated Amount",
        //                         EliminationEntry."Dimension Set ID", GetSingleBusinessUnitCode(), PostingDate,
        //                         SourceDim."Dimension Value Code", true, EliminationEntry."G/L Account", EliminationEntry);
        //             // if EliminationRuleLine."Posting Sign" = EliminationRuleLine."Posting Sign"::"Reverse Sign" then begin
        //             //     EliminationEntry.Validate("EL Calculated Amount", EliminationEntry2."EL Calculated Amount" * -1);
        //             //     EliminationEntry.Validate("EL Calculated Amount (LCY)", EliminationEntry2."EL Calculated Amount" * -1);
        //             // end
        //             // else begin
        //             EliminationEntry.Validate("EL Calculated Amount", EliminationEntry2."EL Calculated Amount" * -1);
        //             EliminationEntry.Validate("EL Calculated Amount (LCY)", EliminationEntry2."EL Calculated Amount" * -1);
        //             // end;

        //             EliminationEntry.Modify(true);
        //             //Update lại Dimension value gốc
        //             if EliminationEntry2."Dimension Set ID" <> 0 then begin
        //                 DimMgt.UpdateGlobalDimFromDimSetID(EliminationEntry2."Dimension Set ID", GlobalDimension1Code, GlobalDimension2Code);
        //                 EliminationEntry2.Validate("Dimension 1 Code", GlobalDimension1Code);
        //                 EliminationEntry2.Validate("Dimension 2 Code", GlobalDimension2Code);
        //                 EliminationEntry2.Modify();
        //             end;
        //             //Update lại Dimension value gốc +
        //         End
        //     End
        //     else begin//Bút toán không tìm thấy đối ứng, thì coi như là Difference account
        //               // if EliminationEntry."Matching Pair Line No." = 0 then begin
        //         EliminationEntry."Is Diff. Amount" := true;
        //         EliminationEntry.Modify();
        //         // end
        //     end;
        //     InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry);
        //     IF AdditionalEntryNo <> 0 then Begin
        //         EliminationEntry2.Get(AdditionalEntryNo);
        //         InsertGenJournalLine(CurrentRule, EliminationRuleLine, EliminationEntry2);
        //     End;
        // End

    end;

    local procedure PrepareRuleForRun(CurrentRule: Record "NWV Elimination Rule"): Boolean
    begin
        EnsurePostingDateAllowed();
        EnsureNoPostedElimination(CurrentRule.Code);

        if not HasRecalculationData(CurrentRule.Code) then
            exit(true);

        if not Confirm(DeleteConfirmQst, false) then
            exit(false);

        DeleteRelatedData(CurrentRule.Code);
        exit(true);
    end;

    local procedure EnsurePostingDateAllowed()
    var
        UserSetup: Record "User Setup";
        GeneralLedgerSetup: Record "General Ledger Setup";
        AllowPostingFrom: Date;
        AllowPostingTo: Date;
    begin
        if UserSetup.Get(UserId) then begin
            AllowPostingFrom := UserSetup."Allow Posting From";
            AllowPostingTo := UserSetup."Allow Posting To";
        end;

        if (AllowPostingFrom = 0D) and (AllowPostingTo = 0D) then begin
            GeneralLedgerSetup.Get();
            AllowPostingFrom := GeneralLedgerSetup."Allow Posting From";
            AllowPostingTo := GeneralLedgerSetup."Allow Posting To";
        end;

        if (AllowPostingFrom <> 0D) and (PostingDate < AllowPostingFrom) then
            Error(PostingDateNotAllowedErr, PostingDate);
        if (AllowPostingTo <> 0D) and (PostingDate > AllowPostingTo) then
            Error(PostingDateNotAllowedErr, PostingDate);
    end;

    local procedure EnsureNoPostedElimination(ElCode: Code[20])
    var
        GLEntry: Record "G/L Entry";
    begin
        GLEntry.SetRange("Posting Date", PostingDate);
        GLEntry.SetRange("NWV EL Code", ElCode);
        if not GLEntry.IsEmpty() then
            Error(RecalculateNotAllowedErr);
    end;

    local procedure HasRecalculationData(ElCode: Code[20]): Boolean
    var
        EliminationEntry: Record "NWV Elimination Entry";
        ICInventoryValuationUPI: Record "NWV IC Inv. Valuation UPI";
        GenJournalLine: Record "Gen. Journal Line";

    begin
        EliminationEntry.SetRange("Posting Date", PostingDate);
        EliminationEntry.SetRange("Elimination Code", ElCode);
        if BusinessUnitFilter <> '' then
            EliminationEntry.SetFilter("Business Unit Code", BusinessUnitFilter);
        if not EliminationEntry.IsEmpty() then
            exit(true);

        if BusinessUnitFilter <> '' then
            ICInventoryValuationUPI.SetFilter("Business Unit Code", BusinessUnitFilter);
        if not ICInventoryValuationUPI.IsEmpty() then
            exit(true);

        GenJournalLine.SetRange("Posting Date", PostingDate);
        GenJournalLine.SetRange("NWV Elimination Trans.", true);
        GenJournalLine.SetRange("NWV EL Code", ElCode);
        if BusinessUnitFilter <> '' then
            GenJournalLine.SetFilter("Business Unit Code", BusinessUnitFilter);
        exit(not GenJournalLine.IsEmpty());
    end;

    local procedure DeleteRelatedData(ElCode: Code[20])
    var
        EliminationEntry: Record "NWV Elimination Entry";
        ICInventoryValuationUPI: Record "NWV IC Inv. Valuation UPI";
        GenJournalLine: Record "Gen. Journal Line";
        lRec_ElRule: Record "NWV Elimination Rule";
        lRec_ConsSetup: Record "NWV Consolidate Setup";
    begin
        GenJournalLine.SetFilter("Posting Date", '%1|%2', PostingDate, calcDate('<+1D>', PostingDate));
        GenJournalLine.SetRange("NWV Elimination Trans.", true);
        GenJournalLine.SetRange("NWV EL Code", ElCode);
        if BusinessUnitFilter <> '' then
            GenJournalLine.SetFilter("Business Unit Code", BusinessUnitFilter);
        if not GenJournalLine.IsEmpty() then
            GenJournalLine.DeleteAll(true);

        if lRec_ElRule.Get(ElCode) and (lRec_ElRule.UPI) then
            if (lRec_ConsSetup.Get()) and
                (lRec_ConsSetup."NWV UPI Calculation" = lRec_ConsSetup."NWV UPI Calculation"::Item) then begin
                ICInventoryValuationUPI.SetRange("Posting Date", PostingDate);
                ICInventoryValuationUPI.SetFilter("Posting Date", '%1|%2', PostingDate, calcDate('<+1D>', PostingDate));
                if BusinessUnitFilter <> '' then
                    ICInventoryValuationUPI.SetFilter("Business Unit Code", BusinessUnitFilter);
                if not ICInventoryValuationUPI.IsEmpty() then
                    ICInventoryValuationUPI.DeleteAll();
            end;
        EliminationEntry.SetFilter("Posting Date", '%1|%2', PostingDate, calcDate('<+1D>', PostingDate));
        EliminationEntry.SetRange("Elimination Code", ElCode);
        if BusinessUnitFilter <> '' then
            EliminationEntry.SetFilter("Business Unit Code", BusinessUnitFilter);

        if not EliminationEntry.IsEmpty() then
            EliminationEntry.DeleteAll();
    end;

    local procedure InsertUPIValuation(PeriodStartDate: Date; PostingDate: Date)
    var
        BusinessUnit: Record "Business Unit";
        ICInventoryValuationUPI: Record "NWV IC Inv. Valuation UPI";
        ICInventoryValuationUPI2: Record "NWV IC Inv. Valuation UPI";
        ItemLedgerEntry: Record "Item Ledger Entry";
        ValueEntry: Record "Value Entry";
        Item: Record Item;
        InvenPostingSetup: Record "Inventory Posting Setup";
        DimSetEntry: Record "Dimension Set Entry";
        KeyText: Text[250];
        ICPartnerCode: Code[20];
    begin
        BusinessUnit.SetFilter("Company Name", BusinessUnitFilter);
        IF BusinessUnit.FindSet() then
            repeat
                ItemLedgerEntry.Reset();
                ItemLedgerEntry.ChangeCompany(BusinessUnit."Company Name");
                ItemLedgerEntry.SetFilter("Posting Date", '<=%1', PostingDate);
                ItemLedgerEntry.SetFilter("Remaining Quantity", '<>%1', 0);
                ItemLedgerEntry.SetFilter("Entry Type", '=%1', ItemLedgerEntry."Entry Type"::Purchase);
                if ItemLedgerEntry.FindSet() then
                    repeat
                        ICPartnerCode := GetDimValue(ItemLedgerEntry."Dimension Set ID", ConsoSetup."NWV IC Partner Code", BusinessUnit."Company Name"); // Assuming Dimension 1 is used for Intercompany Partner. Adjust if needed.
                        IF ICPartnerCode <> '' Then begin
                            Item.Get(ItemLedgerEntry."Item No.");
                            InvenPostingSetup.Get(ItemLedgerEntry."Location Code", Item."Inventory Posting Group");

                            InvenPostingSetup.ChangeCompany(BusinessUnit."Company Name");
                            ICInventoryValuationUPI.Init();
                            ICInventoryValuationUPI."Entry No." := '0';
                            ICInventoryValuationUPI.Validate("Posting Date", PostingDate);
                            ICInventoryValuationUPI.Validate("Business Unit Code", BusinessUnit."Company Name");
                            ICInventoryValuationUPI.Validate("Inventory Posting Group", Item."Inventory Posting Group");
                            ICInventoryValuationUPI.Validate("Inventory G/L Account", InvenPostingSetup."Inventory Account");
                            ICInventoryValuationUPI."IC Partner Code" := ICPartnerCode;
                            ICInventoryValuationUPI.Validate("Location Code", ItemLedgerEntry."Location Code");
                            ICInventoryValuationUPI.Validate("Item No.", ItemLedgerEntry."Item No.");
                            ICInventoryValuationUPI.Validate("Ending Quantity", ItemLedgerEntry."Remaining Quantity");
                            ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                            ICInventoryValuationUPI.Validate("Ending Inventory Value", ItemLedgerEntry."Cost Amount (Actual)");
                            ICInventoryValuationUPI."Unit Cost" := ItemLedgerEntry."Remaining Quantity" <> 0 ? ItemLedgerEntry."Cost Amount (Actual)" / ItemLedgerEntry."Remaining Quantity" : 0;
                            ICInventoryValuationUPI."IC Sale Quantity" := ItemLedgerEntry."Remaining Quantity";
                            ICInventoryValuationUPI."IC Cost Amount" := Item."Unit Cost" * ItemLedgerEntry."Remaining Quantity";
                            ICInventoryValuationUPI."IC Unit Cost" := Item."Unit Cost";
                            ICInventoryValuationUPI."Consolidated Inventory Value" := (Item."Unit Cost" * ItemLedgerEntry."Remaining Quantity");
                            ICInventoryValuationUPI."UPI Amount" := ItemLedgerEntry."Cost Amount (Actual)" - (Item."Unit Cost" * ItemLedgerEntry."Remaining Quantity");
                            ICInventoryValuationUPI.Insert(true);

                            //Reverse Entry for next period calculation
                            ICInventoryValuationUPI2.Init();
                            ICInventoryValuationUPI2."Entry No." := '0';
                            ICInventoryValuationUPI2.Validate("Posting Date", calcDate('<+1D>', PostingDate));
                            ICInventoryValuationUPI2.Validate("Business Unit Code", BusinessUnit."Company Name");
                            ICInventoryValuationUPI2.Validate("Inventory Posting Group", Item."Inventory Posting Group");
                            ICInventoryValuationUPI2.Validate("Inventory G/L Account", InvenPostingSetup."Inventory Account");
                            ICInventoryValuationUPI2."IC Partner Code" := ICPartnerCode;
                            ICInventoryValuationUPI2.Validate("Location Code", ItemLedgerEntry."Location Code");
                            ICInventoryValuationUPI2.Validate("Item No.", ItemLedgerEntry."Item No.");
                            ICInventoryValuationUPI2.Validate("Ending Quantity", ItemLedgerEntry."Remaining Quantity");
                            ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                            ICInventoryValuationUPI2.Validate("Ending Inventory Value", ItemLedgerEntry."Cost Amount (Actual)");
                            ICInventoryValuationUPI2."Unit Cost" := ItemLedgerEntry."Remaining Quantity" <> 0 ? ItemLedgerEntry."Cost Amount (Actual)" / ItemLedgerEntry."Remaining Quantity" : 0;
                            ICInventoryValuationUPI2."IC Sale Quantity" := ItemLedgerEntry."Remaining Quantity";
                            ICInventoryValuationUPI2."IC Cost Amount" := Item."Unit Cost" * ItemLedgerEntry."Remaining Quantity";
                            ICInventoryValuationUPI2."IC Unit Cost" := Item."Unit Cost";
                            ICInventoryValuationUPI2."Consolidated Inventory Value" := (Item."Unit Cost" * ItemLedgerEntry."Remaining Quantity");
                            ICInventoryValuationUPI2."UPI Amount" := -1 * (ItemLedgerEntry."Cost Amount (Actual)" - (Item."Unit Cost" * ItemLedgerEntry."Remaining Quantity"));
                            ICInventoryValuationUPI2.Reversal := true;
                            ICInventoryValuationUPI2.Insert(true);

                        end;
                    until ItemLedgerEntry.Next() = 0;
            until BusinessUnit.Next() = 0;
    end;

    local procedure GetDimValue(DimensionSetID: Integer; DimensionCode: Code[20]; CompanyName: Code[20]): Code[20]
    var
        DimensionSetEntry: Record "Dimension Set Entry";
    begin
        if DimensionCode = '' then
            exit('');
        DimensionSetEntry.ChangeCompany(CompanyName);
        DimensionSetEntry.Reset();
        DimensionSetEntry.SetRange("Dimension Set ID", DimensionSetID);
        DimensionSetEntry.SetRange("Dimension Code", DimensionCode);
        IF DimensionSetEntry.FindFirst() then
            exit(DimensionSetEntry."Dimension Value Code");
    end;



    local procedure CalculateAmountBySourceDimensions(EliminationRuleLine: Record "NWV Elimination Rule Line"; FromDate: Date; ToDate: Date; SourceDimSetID: Integer): Decimal
    var
        GLEntry: Record "G/L Entry";
        TotalAmount: Decimal;
    begin
        if EliminationRuleLine."Elimination Method" = EliminationRuleLine."Elimination Method"::"Fixed Value" then
            exit(EliminationRuleLine."Fixed Amount");

        GLEntry.Reset();
        GLEntry.SetFilter("G/L Account No.", EliminationRuleLine."Source Account");
        GLEntry.SetRange("Posting Date", FromDate, ToDate);
        if SourceDimSetID <> 0 then
            GLEntry.SetRange("Dimension Set ID", SourceDimSetID);
        if BusinessUnitFilter <> '' then
            GLEntry.SetFilter("Business Unit Code", BusinessUnitFilter);

        GLEntry.CalcSums(Amount);
        TotalAmount := GLEntry.Amount;

        exit(TotalAmount);
    end;

    local procedure CalculateAmountBySourceDimensionsID(EliminationRuleLine: Record "NWV Elimination Rule Line"; FromDate: Date; ToDate: Date;
        DimensionSetID: Integer; SourceAccount: code[20]): Decimal
    var
        GLEntry: Record "G/L Entry";
        TotalAmount: Decimal;
    begin
        if EliminationRuleLine."Elimination Method" = EliminationRuleLine."Elimination Method"::"Fixed Value" then
            exit(EliminationRuleLine."Fixed Amount");

        GLEntry.Reset();
        // GLEntry.SetFilter("G/L Account No.", EliminationRuleLine."Source Account");
        GLEntry.SetFilter("G/L Account No.", SourceAccount);
        GLEntry.SetRange("Posting Date", FromDate, ToDate);
        if DimensionSetID <> 0 then
            GLEntry.SetRange("Dimension Set ID", DimensionSetID);
        if BusinessUnitFilter <> '' then
            GLEntry.SetFilter("Business Unit Code", BusinessUnitFilter);

        GLEntry.CalcSums(Amount);
        TotalAmount := GLEntry.Amount;

        exit(TotalAmount);
    end;


    // local procedure BuildSourceAccountList(EliminationRuleLine: Record "NWV Elimination Rule Line"; var TempGLAccount: Record "G/L Account" temporary)
    // var
    //     GLAccount: Record "G/L Account";
    // begin
    //     // Expand the (possibly wildcard/free-text) Source Account filter into the concrete
    //     // G/L accounts it matches, so each account is processed exactly as if the user had
    //     // entered it on its own elimination rule line. When the filter matches nothing
    //     // (blank, Fixed Value, or non-existent account) the original value is kept so the
    //     // existing single-account behaviour is preserved.
    //     TempGLAccount.Reset();
    //     TempGLAccount.DeleteAll();
    //     if EliminationRuleLine."Source Account" <> '' then begin
    //         GLAccount.SetLoadFields("No.");
    //         GLAccount.SetFilter("No.", EliminationRuleLine."Source Account");
    //         if GLAccount.FindSet() then
    //             repeat
    //                 TempGLAccount.Init();
    //                 TempGLAccount."No." := GLAccount."No.";
    //                 TempGLAccount.Insert();
    //             until GLAccount.Next() = 0;
    //     end;
    //     if TempGLAccount.IsEmpty() then begin
    //         TempGLAccount.Init();
    //         TempGLAccount."No." := EliminationRuleLine."Source Account";
    //         TempGLAccount.Insert();
    //     end;
    // end;

    local procedure AccountMatchesFilter(AccountFilter: Text; AccountNo: Code[20]): Boolean
    var
        GLAccount: Record "G/L Account";
    begin
        // Returns true when AccountNo is one of the G/L accounts matched by the free-text
        // Source Account filter (e.g. '131*' matches '131111'). An exact account behaves
        // like a plain equality check.
        if (AccountFilter = '') or (AccountNo = '') then
            exit(false);
        GLAccount.SetLoadFields("No.");
        GLAccount.SetFilter("No.", AccountFilter);
        if GLAccount.FindSet() then
            repeat
                if GLAccount."No." = AccountNo then
                    exit(true);
            until GLAccount.Next() = 0;
        exit(false);
    end;

    local procedure GetDimSetIDsForFilter(var DimensionMgt: Codeunit DimensionManagement)
    begin
        TempDimensionSetIDFilterLine.Reset();
        TempDimensionSetIDFilterLine.SetRange(Code, '');
        TempDimensionSetIDFilterLine.SetRange("Line No.", 1);
        if TempDimensionSetIDFilterLine.FindSet() then
            repeat
                DimensionMgt.GetDimSetIDsForFilter(TempDimensionSetIDFilterLine."Dimension Code",
                  TempDimensionSetIDFilterLine.GetDimensionValueFilter(
                    TempDimensionSetIDFilterLine.Code, TempDimensionSetIDFilterLine."Dimension Code"));
            until TempDimensionSetIDFilterLine.Next() = 0;
    end;

    local procedure GetSourceDimSetID_GLAccountList(EliminationRuleLine: Record "NWV Elimination Rule Line"; var TempGLAccount: Record "NWV GL Account Temp" temporary)
    var
        SourceDim: Record "NWV Elim Source Dim";
        DimSetEntryTemp: Record "Dimension Set Entry" temporary;
        DimSetEntry: Record "Dimension Set Entry";
        DimMgt: Codeunit DimensionManagement;
        lRec_DimValue: Record "Dimension Value";
        GLAccount: Record "G/L Account";
        DimSetIDFilter: TextBuilder;
        DimSetIDFilterPage: Page "Dimension Set ID Filter";
        DimFilter: Text;
        DimensionMgt: Codeunit DimensionManagement;
        DimFilterList: List of [Integer];
        DimIDFilter: Integer;

    begin
        TempDimensionSetIDFilterLine.DeleteAll();
        SourceDim.SetRange("EL Code", EliminationRuleLine."EL Code");
        SourceDim.SetRange("EL Line No.", EliminationRuleLine."EL Line No.");
        if not SourceDim.FindSet() then
            exit;
        DimSetIDFilterPage.SetTempDimensionSetIDFilterLine(TempDimensionSetIDFilterLine);
        repeat
            TempDimensionSetIDFilterLine.Code := '';
            TempDimensionSetIDFilterLine."Dimension Code" := SourceDim."Dimension Code"; //Dim Code
            TempDimensionSetIDFilterLine.SetDimensionValueFilter(SourceDim."Dimension Value Filter");
        until SourceDim.Next() = 0;

        DimSetIDFilterPage.GetTempDimensionSetIDFilterLine(TempDimensionSetIDFilterLine);
        TempDimensionSetIDFilterLine.Reset();
        if not TempDimensionSetIDFilterLine.IsEmpty() then begin
            GetDimSetIDsForFilter(DimensionMgt);
            DimFilter := DimensionMgt.GetDimSetFilter();
            if DimFilter = '' then
                DimFilter := '0&<>0';
        end;

        BuildDimFilterList(DimFilter, DimFilterList);
        TempGLAccount.Reset();
        TempGLAccount.DeleteAll();
        if EliminationRuleLine."Source Account" <> '' then begin
            GLAccount.SetLoadFields("No.");
            GLAccount.SetFilter("No.", EliminationRuleLine."Source Account");
            if GLAccount.FindSet() then
                repeat
                    foreach DimIDFilter in DimFilterList do begin
                        TempGLAccount.Init();
                        TempGLAccount."No." := GLAccount."No.";
                        TempGLAccount."Dimension Set ID" := DimIDFilter;
                        if not TempGLAccount.Insert() then;
                    end;
                until GLAccount.Next() = 0;
        end;
    end;

    local procedure BuildDimFilterList(DimFilter: Text; var DimFilterList: List of [Integer])
    var
        RemainingFilter: Text;
        CurrentFilter: Text;
        SeparatorPos: Integer;
        DimSetID: Integer;
    begin
        Clear(DimFilterList);
        RemainingFilter := DimFilter;

        while RemainingFilter <> '' do begin
            SeparatorPos := StrPos(RemainingFilter, '|');
            if SeparatorPos = 0 then begin
                CurrentFilter := RemainingFilter;
                RemainingFilter := '';
            end else begin
                CurrentFilter := CopyStr(RemainingFilter, 1, SeparatorPos - 1);
                RemainingFilter := CopyStr(RemainingFilter, SeparatorPos + 1);
            end;

            if (CurrentFilter <> '') and Evaluate(DimSetID, CurrentFilter) then
                DimFilterList.Add(DimSetID);
        end;
    end;

    local procedure MatchSourceDimensions(ElCode: Code[20]; ElLineNo: Integer; DimensionSetID: Integer): Boolean
    var
        ElimSourceDim: Record "NWV Elim Source Dim";
        DimensionSetEntry: Record "Dimension Set Entry";
    begin
        ElimSourceDim.SetRange("EL Code", ElCode);
        ElimSourceDim.SetRange("EL Line No.", ElLineNo);
        if not ElimSourceDim.FindSet() then
            exit(true);

        repeat
            DimensionSetEntry.Reset();
            DimensionSetEntry.SetRange("Dimension Set ID", DimensionSetID);
            DimensionSetEntry.SetRange("Dimension Code", ElimSourceDim."Dimension Code");
            if not DimensionSetEntry.FindFirst() then
                exit(false);

            if (ElimSourceDim."Dimension Value Code" <> '') and
               (DimensionSetEntry."Dimension Value Code" <> ElimSourceDim."Dimension Value Code")
            then
                exit(false)
            else
                Exit(true);
        until ElimSourceDim.Next() = 0;

        exit(true);
    end;

    // local procedure FindSwappedCounterpartDimSetID(SourceDimensionSetID: Integer; PairDimensionCode: Code[20]): Integer
    // var
    //     SourceDimEntry: Record "Dimension Set Entry";
    //     CandidateDimEntry: Record "Dimension Set Entry";
    //     CheckDimEntry: Record "Dimension Set Entry";
    //     SwapDimCode1: Code[20];
    //     SwapDimCode2: Code[20];
    //     SwapDimValue1: Code[20];
    //     SwapDimValue2: Code[20];
    //     SwapDimCount: Integer;
    //     CandidateDimensionSetID: Integer;
    //     IsMatch: Boolean;
    //     SourceDimCount: Integer;
    //     CandidateDimCount: Integer;
    // begin
    //     if (SourceDimensionSetID = 0) or (PairDimensionCode = '') then
    //         exit(0);

    //     SourceDimEntry.SetRange("Dimension Set ID", SourceDimensionSetID);
    //     if not SourceDimEntry.FindSet() then
    //         exit(0);

    //     repeat
    //         SourceDimCount += 1;
    //     until SourceDimEntry.Next() = 0;

    //     SourceDimEntry.Reset();
    //     SourceDimEntry.SetRange("Dimension Set ID", SourceDimensionSetID);
    //     SourceDimEntry.SetFilter("Dimension Code", PairDimensionCode);
    //     if SourceDimEntry.FindSet() then
    //         repeat
    //             SwapDimCount += 1;
    //             if SwapDimCount = 1 then begin
    //                 SwapDimCode1 := SourceDimEntry."Dimension Code";
    //                 SwapDimValue1 := SourceDimEntry."Dimension Value Code";
    //             end else
    //                 if SwapDimCount = 2 then begin
    //                     SwapDimCode2 := SourceDimEntry."Dimension Code";
    //                     SwapDimValue2 := SourceDimEntry."Dimension Value Code";
    //                 end else
    //                     exit(0);
    //         until SourceDimEntry.Next() = 0;

    //     // Need exactly 2 dimensions in pair filter (e.g. DEPT|PROJECT) to perform swap.
    //     if (SwapDimCount <> 2) or (SwapDimCode1 = '') or (SwapDimCode2 = '') then
    //         exit(0);

    //     CandidateDimEntry.SetCurrentKey("Dimension Code", "Dimension Value Code");
    //     CandidateDimEntry.SetRange("Dimension Code", SwapDimCode1);
    //     CandidateDimEntry.SetRange("Dimension Value Code", SwapDimValue2);
    //     if not CandidateDimEntry.FindSet() then
    //         exit(0);

    //     repeat
    //         CandidateDimensionSetID := CandidateDimEntry."Dimension Set ID";
    //         IsMatch := true;

    //         CheckDimEntry.Reset();
    //         CheckDimEntry.SetRange("Dimension Set ID", CandidateDimensionSetID);
    //         CheckDimEntry.SetRange("Dimension Code", SwapDimCode2);
    //         if not CheckDimEntry.FindFirst() then
    //             IsMatch := false
    //         else
    //             if CheckDimEntry."Dimension Value Code" <> SwapDimValue1 then
    //                 IsMatch := false;

    //         if IsMatch then begin
    //             SourceDimEntry.Reset();
    //             SourceDimEntry.SetRange("Dimension Set ID", SourceDimensionSetID);
    //             if SourceDimEntry.FindSet() then
    //                 repeat
    //                     CheckDimEntry.Reset();
    //                     CheckDimEntry.SetRange("Dimension Set ID", CandidateDimensionSetID);
    //                     CheckDimEntry.SetRange("Dimension Code", SourceDimEntry."Dimension Code");
    //                     if not CheckDimEntry.FindFirst() then
    //                         IsMatch := false
    //                     else
    //                         if SourceDimEntry."Dimension Code" = SwapDimCode1 then begin
    //                             if CheckDimEntry."Dimension Value Code" <> SwapDimValue2 then
    //                                 IsMatch := false;
    //                         end else
    //                             if SourceDimEntry."Dimension Code" = SwapDimCode2 then begin
    //                                 if CheckDimEntry."Dimension Value Code" <> SwapDimValue1 then
    //                                     IsMatch := false;
    //                             end else
    //                                 if CheckDimEntry."Dimension Value Code" <> SourceDimEntry."Dimension Value Code" then
    //                                     IsMatch := false;
    //                 until (SourceDimEntry.Next() = 0) or (not IsMatch);
    //         end;

    //         if IsMatch then begin
    //             CheckDimEntry.Reset();
    //             CheckDimEntry.SetRange("Dimension Set ID", CandidateDimensionSetID);
    //             CandidateDimCount := CheckDimEntry.Count();
    //             if SourceDimCount = CandidateDimCount then
    //                 exit(CandidateDimensionSetID);
    //         end;
    //     until CandidateDimEntry.Next() = 0;

    //     exit(0);
    // end;

    local procedure GetPeriodStartDate(InputPostingDate: Date; CalculationPeriod: Option Day,Week,Month,Quarter,Year,"Accounting Period"): Date
    begin
        case CalculationPeriod of
            CalculationPeriod::Day:
                exit(InputPostingDate);
            CalculationPeriod::Week:
                exit(CalcDate('<-CW>', InputPostingDate));
            CalculationPeriod::Month:
                exit(CalcDate('<-CM>', InputPostingDate));
            CalculationPeriod::Quarter:
                exit(CalcDate('<-CQ>', InputPostingDate));
            CalculationPeriod::Year:
                exit(CalcDate('<-CY>', InputPostingDate));
            CalculationPeriod::"Accounting Period":
                exit(CalcDate('<-CM>', InputPostingDate));
        end;

        exit(InputPostingDate);
    end;

    local procedure ValidateDate(InputPostingDate: Date; CalculationPeriod: Option Day,Week,Month,Quarter,Year,"Accounting Period") ForecastDate: Date
    var
        lRec_Date: Record "Date";
        lRec_AccountingPeriod: Record "Accounting Period";
    begin
        lRec_Date.SetFilter("Period Start", '<=%1', InputPostingDate);
        lRec_Date.SetAscending("Period Start", false);
        case CalculationPeriod of
            CalculationPeriod::Day:
                ForecastDate := InputPostingDate;
            CalculationPeriod::Week:
                begin
                    lRec_Date.SetRange("Period Type", lRec_Date."Period Type"::Week);
                    if lRec_Date.FindFirst() then
                        ForecastDate := lRec_Date."Period Start";
                end;
            CalculationPeriod::Quarter:
                begin
                    lRec_Date.SetRange("Period Type", lRec_Date."Period Type"::Quarter);
                    if lRec_Date.FindFirst() then
                        ForecastDate := lRec_Date."Period Start";
                end;
            CalculationPeriod::Month:
                begin
                    lRec_Date.SetRange("Period Type", lRec_Date."Period Type"::Month);
                    if lRec_Date.FindFirst() then
                        ForecastDate := lRec_Date."Period Start";
                end;
            CalculationPeriod::Year:
                begin
                    lRec_Date.SetRange("Period Type", lRec_Date."Period Type"::Year);
                    if lRec_Date.FindFirst() then
                        ForecastDate := lRec_Date."Period Start";
                end;
            CalculationPeriod::"Accounting Period":
                begin
                    lRec_AccountingPeriod.SetFilter("Starting Date", '<=%1', InputPostingDate);
                    lRec_AccountingPeriod.SetAscending("Starting Date", false);
                    if lRec_AccountingPeriod.FindFirst() then
                        ForecastDate := lRec_AccountingPeriod."Starting Date";
                end;
        end;

    end;

    local procedure InsertEliminationEntry(EliminationRule: Record "NWV Elimination Rule"; EliminationRuleLine: Record "NWV Elimination Rule Line"; CalculatedAmount: Decimal; DimensionSetID: Integer; BusinessUnitCode: Code[20];
        EntryPostingDate: Date; ICPartnerCode: Code[20]; pIsDiffAmt: Boolean; AccountNo: code[20]; pSourceElEntry: Record "NWV Elimination Entry"): Integer
    VAR
        DimSetEntryTemp: Record "Dimension Set Entry" temporary;
        ElimDestDim: Record "NWV Elim Dest Dim";
        DimMgt: codeunit DimensionManagement;
        EliminationEntry: Record "NWV Elimination Entry";
        SourceDim: Record "NWV Elim Source Dim";
        DestDim: Record "NWV Elim Dest Dim";
        lInt_DimensionSetID: Integer;
        GlobalDimension1Code, GlobalDimension2Code : Code[20];
    begin
        EliminationEntry.Init();
        EliminationEntry."Entry No." := 0;
        EliminationEntry.Validate("Posting Date", EntryPostingDate);
        EliminationEntry.Validate("Elimination Code", EliminationRule.Code);
        EliminationEntry.Validate("Elimination Line No.", EliminationRuleLine."EL Line No.");
        EliminationEntry.Validate("Calculation Period", EliminationRule."Calculation Period");
        EliminationEntry.Validate("Matching Method", EliminationRule."Matching Method");
        EliminationEntry.Validate(UPI, EliminationRule.UPI);
        if BusinessUnitCode <> '' then
            EliminationEntry.Validate("Business Unit Code", BusinessUnitCode);
        IF EliminationRuleLine."Account Specification" = EliminationRuleLine."Account Specification"::Source then
            // EliminationEntry.Validate("G/L Account", EliminationRuleLine."Source Account")
            EliminationEntry.Validate("G/L Account", AccountNo)
        else
            EliminationEntry.Validate("G/L Account", EliminationRuleLine."Destination Account");
        EliminationEntry.Validate("Currency Code", EliminationRuleLine."Currency Code");
        EliminationEntry.Validate("IC Partner Code", ICPartnerCode);
        // if pIsDiffAmt then begin

        // EliminationEntry.Validate("Elimination Line No.", pSourceElEntry."Elimination Line No.");
        // end;

        if pIsDiffAmt then begin
            EliminationEntry."Source Entry No." := pSourceElEntry."Entry No.";
            EliminationEntry.Validate("Matching Pair Line No.", pSourceElEntry."Matching Pair Line No.");
            EliminationEntry.Validate("Elimination Line No.", pSourceElEntry."Elimination Line No.");
            EliminationEntry.Validate("Residual Amount", CalculatedAmount);
            EliminationEntry.Validate("EL Calculated Amount",
                  ApplyPostingSign(EliminationRuleLine, (ABS(pSourceElEntry."Orginal Amount") / pSourceElEntry."Orginal Amount") * EliminationEntry."Residual Amount"));
            EliminationEntry.Validate("EL Calculated Amount (LCY)", EliminationEntry."EL Calculated Amount");
        end else begin
            EliminationEntry.Validate("Matching Pair Line No.", EliminationRuleLine."Matching Pair Line No.");
            EliminationEntry.Validate("Orginal Amount", CalculatedAmount);
        end;
        EliminationEntry.Validate("Is Diff. Amount", pIsDiffAmt);
        IF EliminationRuleLine."Dimension Specification" = EliminationRuleLine."Dimension Specification"::Source then Begin
            EliminationEntry.Validate("Dimension Set ID", DimensionSetID);
        End
        Else Begin
            EliminationEntry.Validate("Dimension Set ID", DimensionSetID);
        End;
        if DimensionSetID <> 0 then begin
            DimMgt.UpdateGlobalDimFromDimSetID(DimensionSetID, GlobalDimension1Code, GlobalDimension2Code);
            EliminationEntry.Validate("Dimension 1 Code", GlobalDimension1Code);
            EliminationEntry.Validate("Dimension 2 Code", GlobalDimension2Code);
        end else begin
            EliminationEntry.Validate("Dimension 1 Code", '');
            EliminationEntry.Validate("Dimension 2 Code", '');
        end;
        EliminationEntry.Validate("Journal Template Name", EliminationRule."Journal Template Name");
        EliminationEntry.Validate("Journal Batch Name", EliminationRule."Journal Batch Name");
        EliminationEntry.Insert(true);
        CreatedEntryCount += 1;
        Exit(EliminationEntry."Entry No.");
    end;

    local procedure InsertEliminationEntryFromUPI(EliminationRule: Record "NWV Elimination Rule"; EliminationRuleLine: Record "NWV Elimination Rule Line"; CalculatedAmount: Decimal; DimensionSetID: Integer; Entity: Code[20];
        EntryPostingDate: Date; ICPartnerCode: Code[20]; pReverse: Boolean; AccountNo: code[20]; pSourceElEntry: Record "NWV Elimination Entry"): Integer
    VAR
        DimMgt: codeunit DimensionManagement;
        EliminationEntry: Record "NWV Elimination Entry";
        ResolvedDimensionSetID: Integer;
        GlobalDimension1Code, GlobalDimension2Code : Code[20];
    begin
        EliminationEntry.Init();
        EliminationEntry."Entry No." := 0;
        EliminationEntry.Validate("Posting Date", EntryPostingDate);
        EliminationEntry.Validate("Elimination Code", EliminationRule.Code);
        EliminationEntry.Validate("Elimination Line No.", EliminationRuleLine."EL Line No.");
        EliminationEntry.Validate("Calculation Period", EliminationRule."Calculation Period");
        EliminationEntry.Validate("Matching Method", EliminationRule."Matching Method");
        EliminationEntry.Validate(UPI, EliminationRule.UPI);
        EliminationEntry.Validate("G/L Account", AccountNo);
        EliminationEntry.Validate("Currency Code", EliminationRuleLine."Currency Code");
        EliminationEntry.Validate("IC Partner Code", ICPartnerCode);
        EliminationEntry.Validate("Matching Pair Line No.", EliminationRuleLine."Matching Pair Line No.");
        EliminationEntry.Validate("Orginal Amount", CalculatedAmount);
        // IF EliminationRuleLine."Dimension Specification" = EliminationRuleLine."Dimension Specification"::Source then Begin
        //     EliminationEntry.Validate("Dimension Set ID", DimensionSetID);
        // End
        // Else Begin
        //     EliminationEntry.Validate("Dimension Set ID", DimensionSetID);
        // End;
        ResolvedDimensionSetID := DimensionSetID;
        if ResolvedDimensionSetID <> 0 then begin
            DimMgt.UpdateGlobalDimFromDimSetID(ResolvedDimensionSetID, GlobalDimension1Code, GlobalDimension2Code);
            EliminationEntry.Validate("Dimension 1 Code", GlobalDimension1Code);
            EliminationEntry.Validate("Dimension 2 Code", GlobalDimension2Code);
        end else begin
            EliminationEntry.Validate("Dimension 1 Code", ICPartnerCode);
            EliminationEntry.Validate("Dimension 2 Code", Entity);
            ResolvedDimensionSetID := GetDimensionSetIDFromGlobalDimensions(
                EliminationEntry."Dimension 1 Code",
                EliminationEntry."Dimension 2 Code");
        end;

        if ResolvedDimensionSetID <> 0 then
            EliminationEntry.Validate("Dimension Set ID", ResolvedDimensionSetID);

        CalculatedAmount := ApplyPostingSign(EliminationRuleLine, CalculatedAmount);
        EliminationEntry.Validate("EL Calculated Amount", CalculatedAmount);
        EliminationEntry.Validate("EL Calculated Amount (LCY)", CalculatedAmount);
        EliminationEntry.Validate("Journal Template Name", EliminationRule."Journal Template Name");
        EliminationEntry.Validate("Journal Batch Name", EliminationRule."Journal Batch Name");
        if pReverse then
            EliminationEntry."Source Entry No." := pSourceElEntry."Entry No.";
        EliminationEntry.Reversal := pReverse;
        EliminationEntry.Insert(true);
        CreatedEntryCount += 1;
        Exit(EliminationEntry."Entry No.");
    end;

    local procedure GetDimensionSetIDFromGlobalDimensions(GlobalDimension1ValueCode: Code[20]; GlobalDimension2ValueCode: Code[20]): Integer
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
    begin
        if (GlobalDimension1ValueCode = '') and (GlobalDimension2ValueCode = '') then
            exit(0);

        GeneralLedgerSetup.Get();

        if (GeneralLedgerSetup."Global Dimension 1 Code" <> '') and (GlobalDimension1ValueCode <> '') then begin
            TempDimSetEntry.Init();
            TempDimSetEntry."Dimension Set ID" := 0;
            TempDimSetEntry.Validate("Dimension Code", GeneralLedgerSetup."Global Dimension 1 Code");
            TempDimSetEntry.Validate("Dimension Value Code", GlobalDimension1ValueCode);
            TempDimSetEntry.Insert();
        end;

        if (GeneralLedgerSetup."Global Dimension 2 Code" <> '') and (GlobalDimension2ValueCode <> '') then begin
            TempDimSetEntry.Init();
            TempDimSetEntry."Dimension Set ID" := 0;
            TempDimSetEntry.Validate("Dimension Code", GeneralLedgerSetup."Global Dimension 2 Code");
            TempDimSetEntry.Validate("Dimension Value Code", GlobalDimension2ValueCode);
            TempDimSetEntry.Insert();
        end;

        if TempDimSetEntry.IsEmpty() then
            exit(0);

        exit(DimMgt.GetDimensionSetID(TempDimSetEntry));
    end;

    local procedure InsertGenJournalLine(EliminationRule: Record "NWV Elimination Rule"; EliminationRuleLine: Record "NWV Elimination Rule Line"; var EliminationEntry: Record "NWV Elimination Entry")
    var
        GenJournalLine: Record "Gen. Journal Line";
        LastLineNo: Integer;
        JournalTemplateRequiredErr: Label 'Journal Template Name is required on Elimination Rule %1.';
        JournalBatchRequiredErr: Label 'Journal Batch Name is required on Elimination Rule %1.';
        lRec_ConsSetup: Record "NWV Consolidate Setup";
    begin
        if EliminationRule."Journal Template Name" = '' then
            Error(JournalTemplateRequiredErr, EliminationRule.Code);
        if EliminationRule."Journal Batch Name" = '' then
            Error(JournalBatchRequiredErr, EliminationRule.Code);

        GenJournalLine.Reset();
        GenJournalLine.SetRange("Journal Template Name", EliminationRule."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", EliminationRule."Journal Batch Name");
        if GenJournalLine.FindLast() then
            LastLineNo := GenJournalLine."Line No.";

        GenJournalLine.Init();
        GenJournalLine.Validate("Journal Template Name", EliminationRule."Journal Template Name");
        GenJournalLine.Validate("Journal Batch Name", EliminationRule."Journal Batch Name");
        GenJournalLine.Validate("Line No.", LastLineNo + 10000);
        GenJournalLine.Validate("Posting Date", EliminationEntry."Posting Date");
        GenJournalLine.Validate("Document Date", EliminationEntry."Posting Date");
        GenJournalLine.Validate("Document No.", CopyStr(StrSubstNo('%1-%2', EliminationRule.Code, Format(EliminationEntry."Posting Date", 0, '<Month,2><Year,2>')), 1, MaxStrLen(GenJournalLine."Document No.")));
        GenJournalLine.Validate("Account Type", GenJournalLine."Account Type"::"G/L Account");
        GenJournalLine.Validate("Account No.", EliminationEntry."G/L Account");
        if EliminationEntry."Business Unit Code" <> '' then
            GenJournalLine.Validate("Business Unit Code", EliminationEntry."Business Unit Code");
        GenJournalLine.Validate(Description, CopyStr(EliminationRuleLine."Posting Description", 1, MaxStrLen(GenJournalLine.Description)));
        if EliminationEntry."Currency Code" <> '' then
            GenJournalLine.Validate("Currency Code", EliminationEntry."Currency Code");
        if EliminationEntry."Dimension Set ID" <> 0 then
            GenJournalLine.Validate("Dimension Set ID", EliminationEntry."Dimension Set ID");
        GenJournalLine.Validate(Amount, EliminationEntry."EL Calculated Amount");
        if EliminationRule."Source Code" <> '' then
            GenJournalLine.Validate("Source Code", EliminationRule."Source Code");

        GenJournalLine."NWV Elimination Trans." := true;
        GenJournalLine."NWV EL Code" := EliminationEntry."Elimination Code";
        GenJournalLine."NWV EL Entry No." := EliminationEntry."Entry No.";
        GenJournalLine."NWV EL Calc. Amount" := EliminationEntry."EL Calculated Amount";
        GenJournalLine."NWV EL Calc. Amount LCY" := EliminationEntry."EL Calculated Amount (LCY)";
        GenJournalLine."NWV EL Source Code" := EliminationRule."Source Code";

        if (EliminationEntry."Match Amount" = 0) and (EliminationEntry.UPI = false) then begin
            lRec_ConsSetup.Get();
            if lRec_ConsSetup."NWV Elimination Diff." = lRec_ConsSetup."NWV Elimination Diff."::"Post to Account" then begin
                lRec_ConsSetup.TestField("NWV Diff. GL Account");
                GenJournalLine.Validate("Bal. Account No.", lRec_ConsSetup."NWV Diff. GL Account");
                GenJournalLine.Validate("Dimension Set ID", EliminationEntry."Dimension Set ID");
            end;
        end;

        GenJournalLine.Insert(true);

        EliminationEntry."Inserted to Journal" := true;
        EliminationEntry.Modify(true);
    end;

    local procedure InsertGenJnlLineFromDataTemp(EliminationRule: Record "NWV Elimination Rule"; EliminationRuleLine: Record "NWV Elimination Rule Line"; DataTemp: Record "NWV Temp Table")
    var
        GenJournalLine: Record "Gen. Journal Line";
        DimSetEntryTemp: Record "Dimension Set Entry" temporary;
        DimMgt: Codeunit DimensionManagement;
        SourceDim: Record "NWV Elim Source Dim";
        DestDim: Record "NWV Elim Dest Dim";
        LastLineNo: Integer;
        CurrentAmount: Decimal;
        DimensionSetID: Integer;
        JournalTemplateRequiredErr: Label 'Journal Template Name is required on Elimination Rule %1.';
        JournalBatchRequiredErr: Label 'Journal Batch Name is required on Elimination Rule %1.';
    begin
        if EliminationRule."Journal Template Name" = '' then
            Error(JournalTemplateRequiredErr, EliminationRule.Code);
        if EliminationRule."Journal Batch Name" = '' then
            Error(JournalBatchRequiredErr, EliminationRule.Code);

        CurrentAmount := ApplyPostingSign(EliminationRuleLine, DataTemp.Decimal_1);
        if CurrentAmount = 0 then
            exit;

        // Build Dimension Set ID
        IF EliminationRuleLine."Dimension Specification" = EliminationRuleLine."Dimension Specification"::Source then begin
            SourceDim.SetRange("EL Code", EliminationRuleLine."EL Code");
            SourceDim.SetRange("EL Line No.", EliminationRuleLine."EL Line No.");
            DimSetEntryTemp.DeleteAll();
            if SourceDim.FindSet() then
                repeat
                    DimSetEntryTemp.Init();
                    DimSetEntryTemp."Dimension Set ID" := 0;
                    DimSetEntryTemp.Validate("Dimension Code", SourceDim."Dimension Code");
                    DimSetEntryTemp.Validate("Dimension Value Code", SourceDim."Dimension Value Code");
                    DimSetEntryTemp.Insert();
                until SourceDim.Next() = 0;
            DimensionSetID := DimMgt.GetDimensionSetID(DimSetEntryTemp);
        end else begin
            DestDim.SetRange("EL Code", EliminationRuleLine."EL Code");
            DestDim.SetRange("EL Line No.", EliminationRuleLine."EL Line No.");
            DimSetEntryTemp.DeleteAll();
            if DestDim.FindSet() then
                repeat
                    DimSetEntryTemp.Init();
                    DimSetEntryTemp."Dimension Set ID" := 0;
                    DimSetEntryTemp.Validate("Dimension Code", DestDim."Dimension Code");
                    DimSetEntryTemp.Validate("Dimension Value Code", DestDim."Dimension Value Code");
                    DimSetEntryTemp.Insert();
                until DestDim.Next() = 0;
            DimensionSetID := DimMgt.GetDimensionSetID(DimSetEntryTemp);
        end;

        // Insert Gen. Journal Line
        GenJournalLine.Reset();
        GenJournalLine.SetRange("Journal Template Name", EliminationRule."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", EliminationRule."Journal Batch Name");
        if GenJournalLine.FindLast() then
            LastLineNo := GenJournalLine."Line No.";

        GenJournalLine.Init();
        GenJournalLine.Validate("Journal Template Name", EliminationRule."Journal Template Name");
        GenJournalLine.Validate("Journal Batch Name", EliminationRule."Journal Batch Name");
        GenJournalLine.Validate("Line No.", LastLineNo + 10000);
        GenJournalLine.Validate("Posting Date", PostingDate);
        GenJournalLine.Validate("Document Date", PostingDate);
        GenJournalLine.Validate("Document No.", CopyStr(StrSubstNo('%1-%2', EliminationRule.Code, Format(PostingDate, 0, '<Month,2><Year,2>')), 1, MaxStrLen(GenJournalLine."Document No.")));
        GenJournalLine.Validate("Account Type", GenJournalLine."Account Type"::"G/L Account");
        IF EliminationRuleLine."Account Specification" = EliminationRuleLine."Account Specification"::Source then
            GenJournalLine.Validate("Account No.", EliminationRuleLine."Source Account")
        else
            GenJournalLine.Validate("Account No.", EliminationRuleLine."Destination Account");
        if DataTemp.Code_3 <> '' then
            GenJournalLine.Validate("Business Unit Code", CopyStr(DataTemp.Code_3, 1, 20));
        GenJournalLine.Validate(Description, CopyStr(EliminationRuleLine."Posting Description", 1, MaxStrLen(GenJournalLine.Description)));
        if EliminationRuleLine."Currency Code" <> '' then
            GenJournalLine.Validate("Currency Code", EliminationRuleLine."Currency Code");
        if DimensionSetID <> 0 then
            GenJournalLine.Validate("Dimension Set ID", DimensionSetID);
        GenJournalLine.Validate(Amount, CurrentAmount);
        if EliminationRule."Source Code" <> '' then
            GenJournalLine.Validate("Source Code", EliminationRule."Source Code");

        GenJournalLine."NWV Elimination Trans." := true;
        GenJournalLine."NWV EL Code" := EliminationRule.Code;
        GenJournalLine."NWV EL Calc. Amount" := CurrentAmount;
        GenJournalLine."NWV EL Calc. Amount LCY" := CurrentAmount;
        GenJournalLine."NWV EL Source Code" := EliminationRule."Source Code";
        GenJournalLine.Insert(true);

        CreatedEntryCount += 1;
    end;

    local procedure GetSingleBusinessUnitCode(): Code[20]
    begin
        if (BusinessUnitFilter <> '') and (StrPos(BusinessUnitFilter, '|') = 0) and (StrPos(BusinessUnitFilter, '..') = 0) and (StrPos(BusinessUnitFilter, '*') = 0) then
            exit(CopyStr(BusinessUnitFilter, 1, 20));

        exit('');
    end;

    local procedure ApplyPostingSign(EliminationRuleLine: Record "NWV Elimination Rule Line"; Amount: Decimal): Decimal
    begin
        if EliminationRuleLine."Posting Sign" = EliminationRuleLine."Posting Sign"::"Reverse Sign" then
            exit(-Amount);

        exit(Amount);
    end;

    local procedure CaclGroupTotalAmount(ElCode: Code[20]; ElLineNo: Integer; pDim1: Code[20]; pDim2: Code[20]): Decimal
    var
        EliminationEntry: Record "NWV Elimination Entry";
        lTotalAmount: Decimal;
    begin
        EliminationEntry.Reset();
        EliminationEntry.SetRange("Elimination Code", ElCode);
        EliminationEntry.SetRange("Elimination Line No.", ElLineNo);
        EliminationEntry.SetRange("Dimension 1 Code", pDim1);
        EliminationEntry.SetRange("Dimension 2 Code", pDim2);
        EliminationEntry.SetLoadFields("Orginal Amount");
        if EliminationEntry.FindSet(false) then
            repeat
                lTotalAmount += Abs(EliminationEntry."Orginal Amount");
            until EliminationEntry.Next() = 0;

        exit(lTotalAmount);
    end;

    local procedure GetMinGroupTotalByElCode(ElCode: Code[20]; pDimCode1: Code[20]; pDimCode2: Code[20]): Decimal
    var
        EliminationEntry: Record "NWV Elimination Entry";
        MinGroupTotal: Decimal;
    begin
        EliminationEntry.Reset();
        EliminationEntry.SetRange("Elimination Code", ElCode);
        EliminationEntry.SetRange("Dimension 1 Code", pDimCode1);
        EliminationEntry.SetRange("Dimension 2 Code", pDimCode2);
        EliminationEntry.SetLoadFields("Group Total");
        if not EliminationEntry.FindSet(false) then
            exit(0);

        MinGroupTotal := EliminationEntry."Group Total";
        repeat
            if EliminationEntry."Group Total" < MinGroupTotal then
                MinGroupTotal := EliminationEntry."Group Total";
        until EliminationEntry.Next() = 0;

        exit(MinGroupTotal);
    end;


    var
        ConsoSetup: Record "NWV Consolidate Setup";
        TempNo: Integer;
        TempDimensionSetIDFilterLine: Record "Dimension Set ID Filter Line" temporary;
}
