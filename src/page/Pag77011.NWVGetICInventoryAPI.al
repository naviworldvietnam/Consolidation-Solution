page 77011 "NWV Get IC Inventory API"
{
    APIGroup = 'NWVCons';
    APIPublisher = 'NWV';
    APIVersion = 'v1.0';
    ApplicationArea = All;
    Caption = 'nwvGetICInventory';
    DelayedInsert = true;
    EntityName = 'CONSGetIC';
    EntitySetName = 'consGetICs';
    PageType = API;
    SourceTable = "Item Ledger Entry";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId)
                {
                    ApplicationArea = Api;
                }
                field(entryno; Rec."Entry No.")
                {

                }
                field(bu; gBU)
                {

                }
                field(postingdate; Rec."Posting Date")
                {

                }
                field(locationcode; Rec."Location Code")
                {

                }
                field(icpartnercode; gICPartnerCode)
                {

                }
                field(productcategory; gProductCategory)
                {

                }
                field(entity; gEntityCode)
                {

                }
                field(icpartnercodefilter; Rec."Global Dimension 1 Code")
                {
                    Caption = 'IC Partner Code Filter';
                }
                field(productcatefilter; Rec."Global Dimension 2 Code")
                {
                    Caption = 'Product Category Filter';
                }
                field(entityfilter; Rec."Source No.")
                {
                    Caption = 'Entity Filter';
                }
                field(postingdatefilter; Rec."Document Date")
                {
                    Caption = 'Posting Date Filter';
                }
                field(itemno; Rec."Item No.")
                {

                }
                field(endingqty; Rec."Remaining Qty. By Date")
                {

                }
                field(endingvalue; gEndingInvValue)
                {

                }
                field(inventorypostgroup; gInvPostGroup)
                {

                }
                field(invtglaccount; gInvtGLAccount)
                {

                }
                field(upiamount; gUPIAmount)
                {

                }
                field(consvalueamount; gConsValueAmount)
                {

                }
                field(entrytype; Rec."Entry Type")
                {

                }
                field(unitcost; gUnitCost)
                {

                }
                field(description; Rec.Description)
                {

                }
                field(costAmtAct; gCostAmtAct)
                {

                }
                field(costAmtExp; gCostAmtExp)
                {

                }
                field(salesAmtAct; gSalesAmtAct)
                {

                }
                field(salesAmtExp; gSalesAmtExp)
                {

                }
                field(quantity; Rec.Quantity)
                {

                }
                field(sourceType; Rec."Source Type")
                {
                    ApplicationArea = All;
                    //0: Remaining IC Inventory
                    //1: IC Purchases
                    //2: IC Purchases & Sales
                }
                field(avgunitcost; gAvgUnitCost)
                {

                }
                field(avgcostamount; gAvgCostAmount)
                {

                }
            }
        }
    }


    var
        DimIDFilter: Text;
        gSourceType: Enum "Analysis Source Type";
        gUPIAmount: Decimal;
        gInvPostGroup: Code[20];
        gItemLedEntry: Record "Item Ledger Entry";
        gBU: Code[20];
        gICPartnerCode: Code[20];
        gProductCategory: Code[20];

        gStartDate, gEndDate : Date;
        gEntityCode: Code[20];
        gEntityCodeParam: Code[20];
        gPostingDateParam: Date;
        gEntityDimFieldNo: Integer;
        gEndingQty: Decimal;
        gEndingInvValue: Decimal;
        gInvtGLAccount: Code[20];
        gConsValueAmount: Decimal;
        gUnitCost: Decimal;
        gDimensionCodeSetup: Code[20];
        gICPartnerCodeParam: Code[20];
        gProductCategoryParam: Code[20];

        gICCodeMapping: Code[20];
        gProductMapping: Code[20];
        gDimNumber: Integer;
        gICDimFieldNo: Integer;
        gLastItemNo: Code[20];
        gLastItemUnitCost: Decimal;
        gLastItemInvPostGroup: Code[20];
        gLastItemFound: Boolean;
        gCostAmtExp, gCostAmtAct : Decimal;
        gSalesAmtExp, gSalesAmtAct : Decimal;
        TempDimensionSetIDFilterLine: Record "Dimension Set ID Filter Line" temporary;
        gEndingInvoicedValue, gEndingInvoicedQty : Decimal;
        gAvgUnitCost, gAvgCostAmount : Decimal;


    trigger OnOpenPage()
    var
        lRec_Dimension: Record Dimension;
        lRec_GLSetup: Record "General Ledger Setup";
        DimSetIDFilter: TextBuilder;
        DimSetIDFilterPage: Page "Dimension Set ID Filter";

        DimFilter: Text;
        DimensionMgt: Codeunit DimensionManagement;
        DimFilterList: List of [Integer];

        Temp: Text;
    begin
        Rec.SetLoadFields("Entry No.", "Posting Date", "Location Code", "Item No.", "Remaining Quantity", "Entry Type", "Global Dimension 1 Code", "Global Dimension 2 Code", "Source No.");

        gICPartnerCodeParam := CopyStr(Rec.GetFilter("Global Dimension 1 Code"), 1, MaxStrLen(gICPartnerCodeParam));
        gProductCategoryParam := CopyStr(Rec.GetFilter("Global Dimension 2 Code"), 1, MaxStrLen(gProductCategoryParam));
        gEntityCodeParam := CopyStr(Rec.GetFilter("Source No."), 1, MaxStrLen(gEntityCodeParam));
        gSourceType := Rec.GetRangeMin("Source Type");
        if Rec.GetFilter("Posting Date") <> '' then
            gPostingDateParam := Rec.GetRangeMax("Posting Date");
        GetMonthPeriod(gPostingDateParam, gStartDate, gEndDate);

        Rec.SetRange("Global Dimension 1 Code");
        Rec.SetRange("Global Dimension 2 Code");
        Rec.SetRange("Source No.");
        Rec.SetRange("Posting Date");
        Rec.SetRange("Source Type");


        // Rec.SetRange("Entry Type", Rec."Entry Type"::Purchase);

        // Resolve once which dimension "column" holds the IC Partner Code (invariant for the whole request).
        if gICPartnerCodeParam <> '' then begin
            DimSetIDFilterPage.SetTempDimensionSetIDFilterLine(TempDimensionSetIDFilterLine);
            TempDimensionSetIDFilterLine.Code := '';
            TempDimensionSetIDFilterLine."Dimension Code" := gICPartnerCodeParam; //Dim Code
            TempDimensionSetIDFilterLine.SetDimensionValueFilter('<>''''');


            DimSetIDFilterPage.GetTempDimensionSetIDFilterLine(TempDimensionSetIDFilterLine);
            TempDimensionSetIDFilterLine.Reset();
            if not TempDimensionSetIDFilterLine.IsEmpty() then begin
                GetDimSetIDsForFilter(DimensionMgt);
                DimFilter := DimensionMgt.GetDimSetFilter();
                if DimFilter = '' then
                    DimFilter := '0&<>0';
            end;
            BuildDimFilterList(DimFilter, DimFilterList);
            DimIDFilter := DimFilterListToText(DimFilterList);
            Rec.SetFilter("Dimension Set ID", DimIDFilter);
        end;
        case gSourceType of
            gSourceType::" ":  //0: Remaining IC Inventory
                begin
                    Rec.SetFilter("Date Filter", '..%1', gEndDate);
                end;
            gSourceType::Customer, gSourceType::Vendor:
                //1: IC Purchases         
                //2: IC Purchases & Sales
                begin
                    Rec.SetRange("Posting Date", gStartDate, gEndDate);
                    Rec.SetFilter("Date Filter", '..%1', gEndDate);
                end;
        end;

        // Rec.SetRange("Item No.", '12316900003');
        //Fiter Dimension Code Mapping <> ''
        FindDimensionMapping(gICPartnerCodeParam, gProductCategoryParam);
    end;

    trigger OnAfterGetRecord()
    var
        lRec_Item: Record Item;
        lRec_ValueEntries: Record "Value Entry";
        lRec_DimSetEntry: Record "Dimension Set Entry";
    begin
        Clear(gICPartnerCode);
        Clear(gInvPostGroup);
        Clear(gInvtGLAccount);
        Clear(gEndingInvValue);
        clear(gUPIAmount);
        clear(gConsValueAmount);
        Clear(gUnitCost);
        Clear(gProductCategory);
        Clear(gEntityCode);
        Clear(gSalesAmtAct);
        Clear(gSalesAmtExp);
        Clear(gCostAmtAct);
        Clear(gCostAmtExp);
        Clear(gEndingInvoicedQty);
        clear(gEndingInvoicedValue);
        gItemLedEntry.Reset();
        Rec.CalcFields("Cost Amount (Actual)");
        // Rec.SetRange("Posting Date", gStartDate, gEndDate);        
        gItemLedEntry.SetRange("Item No.", Rec."Item No.");
        gItemLedEntry.SetFilter("Dimension Set ID", DimIDFilter);
        gItemLedEntry.SetRange("Posting Date", gStartDate, gEndDate);
        gItemLedEntry.SetFilter("Date Filter", '..%1', gEndDate);
        gItemLedEntry.CalcFields("Remaining Qty. by Date");
        // gEndingInvValue := Rec."Cost Amount (Actual)";

        // Cache Item lookup: many entries share the same item.
        // if (Rec."Item No." <> gLastItemNo) then begin
        gLastItemNo := Rec."Item No.";
        lRec_Item.SetLoadFields("Inventory Posting Group", "Unit Cost");
        gLastItemFound := lRec_Item.Get(Rec."Item No.");
        if gLastItemFound then begin
            gLastItemInvPostGroup := lRec_Item."Inventory Posting Group";
            gLastItemUnitCost := lRec_Item."Unit Cost";
            //Hieu Nguyen update 02/12/2026
            CalculateEndingInvoicedValues(lRec_Item, gEndDate, gEndingInvoicedValue, gEndingInvoicedQty);
            //
        end;

        // end;

        if gLastItemFound then begin
            gInvPostGroup := gLastItemInvPostGroup;
            // gUPIAmount := gEndingInvValue - (gLastItemUnitCost * Rec."Remaining Quantity");
            // gUPIAmount := gEndingInvValue - (gLastItemUnitCost * Rec."Remaining Qty. by Date");
            // gConsValueAmount := (gLastItemUnitCost * Rec."Remaining Quantity");
            gConsValueAmount := (gLastItemUnitCost * gItemLedEntry."Remaining Qty. by Date");

            // if Rec."Remaining Quantity" <> 0 then
            //     gUnitCost := gEndingInvValue / Rec."Remaining Quantity";
            lRec_ValueEntries.SetRange("Item Ledger Entry No.", Rec."Entry No.");
            if lRec_ValueEntries.FindSet() then begin
                lRec_ValueEntries.CalcSums("Cost Amount (Actual)");
                lRec_ValueEntries.CalcSums("Cost Amount (Expected)");
                lRec_ValueEntries.CalcSums("Sales Amount (Actual)");
                lRec_ValueEntries.CalcSums("Sales Amount (Expected)");
                if rec.Quantity <> 0 then
                    // gEndingInvValue := (lRec_ValueEntries."Cost Amount (Actual)" * Rec."Remaining Quantity") / Rec.Quantity;
                    gEndingInvValue := (lRec_ValueEntries."Cost Amount (Actual)" * gItemLedEntry."Remaining Qty. by Date") / Rec.Quantity;
                gUnitCost := lRec_ValueEntries."Cost per Unit";
                gCostAmtAct := lRec_ValueEntries."Cost Amount (Actual)";
                gCostAmtExp := lRec_ValueEntries."Cost Amount (Expected)";
                gSalesAmtAct := lRec_ValueEntries."Sales Amount (Actual)";
                gSalesAmtExp := lRec_ValueEntries."Sales Amount (Expected)";
            end;
        end;
        gProductCategory := GetProductCategory(gProductMapping, Rec."Global Dimension 2 Code");

        //IC PARTNER CODE / ENTITY CODE - only touch the resolved dimension column
        lRec_DimSetEntry.Reset;
        lRec_DimSetEntry.SetRange("Dimension Set ID", Rec."Dimension Set ID");
        if lRec_DimSetEntry.FindSet() then
            repeat
                if lRec_DimSetEntry."Dimension Code" = gICPartnerCodeParam then
                    gICPartnerCode := lRec_DimSetEntry."Dimension Value Code";
                if lRec_DimSetEntry."Dimension Code" = gEntityCodeParam then
                    gEntityCode := lRec_DimSetEntry."Dimension Value Code";
            until lRec_DimSetEntry.Next() = 0;

    end;

    local procedure GetProductCategory(pDimCode: code[20]; pDimValueBU: Code[20]): Code[20]
    var
        lRec_DimValue: Record "Dimension Value";
    begin
        if lRec_DimValue.Get(pDimCode, pDimValueBU) then
            exit(lRec_DimValue."Consolidation Code");
    end;

    local procedure CalculateEndingInvoicedValues(Item: Record Item; EndingDate: Date; var EndingInvoicedValue: Decimal; var EndingInvoicedQty: Decimal)
    var
        ValueEntry: Record "Value Entry";
        IncreaseInvoicedValue: Decimal;
        IncreaseInvoicedQty: Decimal;
        DecreaseInvoicedValue: Decimal;
        DecreaseInvoicedQty: Decimal;
    begin
        // if (gAvgCostAmount <> 0) or (gConsValueAmount <> 0) then exit;
        EndingInvoicedValue := 0;
        EndingInvoicedQty := 0;
        if EndingDate = 0D then
            EndingDate := DMY2Date(31, 12, 9999);

        ValueEntry.SetRange("Item No.", Item."No.");
        ValueEntry.SetFilter("Variant Code", Item.GetFilter("Variant Filter"));
        ValueEntry.SetFilter("Location Code", Item.GetFilter("Location Filter"));
        ValueEntry.SetFilter("Global Dimension 1 Code", Item.GetFilter("Global Dimension 1 Filter"));
        ValueEntry.SetFilter("Global Dimension 2 Code", Item.GetFilter("Global Dimension 2 Filter"));
        ValueEntry.SetRange("Posting Date", 0D, EndingDate);
        if ValueEntry.IsEmpty() then
            exit;

        ValueEntry.SetFilter(
            "Item Ledger Entry Type", '%1|%2|%3|%4',
            ValueEntry."Item Ledger Entry Type"::Purchase,
            ValueEntry."Item Ledger Entry Type"::"Positive Adjmt.",
            ValueEntry."Item Ledger Entry Type"::Output,
            ValueEntry."Item Ledger Entry Type"::"Assembly Output");
        ValueEntry.CalcSums("Cost Amount (Actual)", "Invoiced Quantity");
        AssignInvoicedAmounts(ValueEntry, IncreaseInvoicedValue, IncreaseInvoicedQty, 1);

        ValueEntry.SetFilter(
            "Item Ledger Entry Type", '%1|%2|%3|%4',
            ValueEntry."Item Ledger Entry Type"::Sale,
            ValueEntry."Item Ledger Entry Type"::"Negative Adjmt.",
            ValueEntry."Item Ledger Entry Type"::Consumption,
            ValueEntry."Item Ledger Entry Type"::"Assembly Consumption");
        ValueEntry.CalcSums("Cost Amount (Actual)", "Invoiced Quantity");
        AssignInvoicedAmounts(ValueEntry, DecreaseInvoicedValue, DecreaseInvoicedQty, -1);

        ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Transfer);
        if ValueEntry.FindSet() then
            repeat
                if true in [ValueEntry."Valued Quantity" < 0, not IsOutboundItemEntry(ValueEntry."Item Ledger Entry No.", Item)] then
                    AssignInvoicedAmounts(ValueEntry, DecreaseInvoicedValue, DecreaseInvoicedQty, -1)
                else
                    AssignInvoicedAmounts(ValueEntry, IncreaseInvoicedValue, IncreaseInvoicedQty, 1);
            until ValueEntry.Next() = 0;

        EndingInvoicedValue := IncreaseInvoicedValue - DecreaseInvoicedValue;
        EndingInvoicedQty := IncreaseInvoicedQty - DecreaseInvoicedQty;

        if EndingInvoicedQty <> 0 then
            gAvgUnitCost := gEndingInvoicedValue / gEndingInvoicedQty;
        gAvgCostAmount := gAvgUnitCost * gItemLedEntry."Remaining Qty. by Date";
    end;

    local procedure AssignInvoicedAmounts(ValueEntry: Record "Value Entry"; var InvoicedValue: Decimal; var InvoicedQty: Decimal; Sign: Decimal)
    begin
        InvoicedValue += ValueEntry."Cost Amount (Actual)" * Sign;
        InvoicedQty += ValueEntry."Invoiced Quantity" * Sign;
    end;

    local procedure IsOutboundItemEntry(ItemLedgerEntryNo: Integer; Item: Record Item): Boolean
    var
        ItemApplicationEntry: Record "Item Application Entry";
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ItemApplicationEntry.SetCurrentKey("Item Ledger Entry No.");
        ItemApplicationEntry.SetRange("Item Ledger Entry No.", ItemLedgerEntryNo);
        if not ItemApplicationEntry.FindFirst() then
            exit(true);

        ItemLedgerEntry.SetRange("Item No.", Item."No.");
        ItemLedgerEntry.SetFilter("Variant Code", Item.GetFilter("Variant Filter"));
        ItemLedgerEntry.SetFilter("Location Code", Item.GetFilter("Location Filter"));
        ItemLedgerEntry.SetFilter("Global Dimension 1 Code", Item.GetFilter("Global Dimension 1 Filter"));
        ItemLedgerEntry.SetFilter("Global Dimension 2 Code", Item.GetFilter("Global Dimension 2 Filter"));
        ItemLedgerEntry.SetRange("Entry No.", ItemApplicationEntry."Outbound Item Entry No.");
        exit(ItemLedgerEntry.IsEmpty());
    end;

    local procedure FindDimensionMapping(pICPartnerCode: Code[20]; pProductCateCode: Code[20])
    var
        lRec_Item: Record Item;
        InvenPostingSetup: Record "Inventory Posting Setup";
        lRec_Dimension: Record Dimension;
        lRec_GLSetup: Record "General Ledger Setup";
    begin
        //PROD CATEGORY
        if pProductCateCode <> '' then begin
            lRec_Dimension.SetRange("Consolidation Code", pProductCateCode);
            if lRec_Dimension.FindFirst() then begin
                lRec_GLSetup.Get();
                if lRec_GLSetup."Global Dimension 1 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Global Dimension 1 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Global Dimension 2 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Global Dimension 2 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Shortcut Dimension 3 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Shortcut Dimension 3 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Shortcut Dimension 4 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Shortcut Dimension 4 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Shortcut Dimension 5 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Shortcut Dimension 5 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Shortcut Dimension 6 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Shortcut Dimension 6 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Shortcut Dimension 7 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Shortcut Dimension 7 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
                if lRec_GLSetup."Shortcut Dimension 8 Code" = lRec_Dimension.Code then begin
                    Rec.SetFilter("Shortcut Dimension 8 Code", '<>%1', '');
                    gProductMapping := lRec_Dimension.Code;
                end;
            end;
        end;
        //PROD CATEGORY +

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

    local procedure DimFilterListToText(DimFilterList: List of [Integer]): Text
    var
        TextBuilder: TextBuilder;
        DimSetID: Integer;
    begin
        foreach DimSetID in DimFilterList do begin
            if TextBuilder.Length() > 0 then
                TextBuilder.Append('|');
            TextBuilder.Append(Format(DimSetID, 0, 9));
        end;
        exit(TextBuilder.ToText());
    end;

    local procedure GetMonthPeriod(pDate: Date; var pStartDate: Date; var pEndDate: Date)
    begin
        pStartDate := 0D;
        pEndDate := 0D;
        if pDate = 0D then
            exit;
        pStartDate := CalcDate('<-CM>', pDate);  // ngày đầu tháng
        pEndDate := CalcDate('<CM>', pDate);     // ngày cuối tháng
    end;

}
