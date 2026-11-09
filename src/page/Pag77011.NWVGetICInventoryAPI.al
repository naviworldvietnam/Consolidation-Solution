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

            }
        }
    }


    var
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


    trigger OnOpenPage()
    var
        lRec_Dimension: Record Dimension;
        lRec_GLSetup: Record "General Ledger Setup";
        DimSetIDFilter: TextBuilder;
        DimSetIDFilterPage: Page "Dimension Set ID Filter";

        DimFilter: Text;
        DimensionMgt: Codeunit DimensionManagement;
        DimFilterList: List of [Integer];
        DimIDFilter: Text;
        Temp: Text;
    begin
        Rec.SetLoadFields("Entry No.", "Posting Date", "Location Code", "Item No.", "Remaining Quantity", "Entry Type", "Global Dimension 1 Code", "Global Dimension 2 Code", "Source No.");

        gICPartnerCodeParam := CopyStr(Rec.GetFilter("Global Dimension 1 Code"), 1, MaxStrLen(gICPartnerCodeParam));
        gProductCategoryParam := CopyStr(Rec.GetFilter("Global Dimension 2 Code"), 1, MaxStrLen(gProductCategoryParam));
        gEntityCodeParam := CopyStr(Rec.GetFilter("Source No."), 1, MaxStrLen(gEntityCodeParam));
        if Rec.GetFilter("Posting Date") <> '' then
            gPostingDateParam := Rec.GetRangeMax("Posting Date");
        GetMonthPeriod(gPostingDateParam, gStartDate, gEndDate);
        Rec.SetRange("Global Dimension 1 Code");
        Rec.SetRange("Global Dimension 2 Code");
        Rec.SetRange("Source No.");
        Rec.SetRange("Posting Date");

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

        Rec.SetRange("Posting Date", gStartDate, gEndDate);
        Rec.SetFilter("Date Filter", '..%1', gEndDate);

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
        Rec.CalcFields("Cost Amount (Actual)");
        Rec.CalcFields("Remaining Qty. by Date");
        // gEndingInvValue := Rec."Cost Amount (Actual)";

        // Cache Item lookup: many entries share the same item.
        if (Rec."Item No." <> gLastItemNo) then begin
            gLastItemNo := Rec."Item No.";
            lRec_Item.SetLoadFields("Inventory Posting Group", "Unit Cost");
            gLastItemFound := lRec_Item.Get(Rec."Item No.");
            if gLastItemFound then begin
                gLastItemInvPostGroup := lRec_Item."Inventory Posting Group";
                gLastItemUnitCost := lRec_Item."Unit Cost";
            end;
        end;

        if gLastItemFound then begin
            gInvPostGroup := gLastItemInvPostGroup;
            // gUPIAmount := gEndingInvValue - (gLastItemUnitCost * Rec."Remaining Quantity");
            gUPIAmount := gEndingInvValue - (gLastItemUnitCost * Rec."Remaining Qty. by Date");
            // gConsValueAmount := (gLastItemUnitCost * Rec."Remaining Quantity");
            gConsValueAmount := (gLastItemUnitCost * Rec."Remaining Qty. by Date");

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
                    gEndingInvValue := (lRec_ValueEntries."Cost Amount (Actual)" * Rec."Remaining Qty. by Date") / Rec.Quantity;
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
