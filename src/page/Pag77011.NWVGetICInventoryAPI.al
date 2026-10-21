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
                field(entity; gEntity)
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
                field(itemno; Rec."Item No.")
                {

                }
                field(endingqty; Rec."Remaining Quantity")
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
        gEntity: Code[20];
        gEntityCodeParam: Code[20];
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


    trigger OnOpenPage()
    var
        lRec_Dimension: Record Dimension;
        lRec_GLSetup: Record "General Ledger Setup";
    begin
        Rec.SetLoadFields("Entry No.", "Posting Date", "Location Code", "Item No.", "Remaining Quantity", "Entry Type", "Global Dimension 1 Code", "Global Dimension 2 Code", "Source No.");

        gICPartnerCodeParam := CopyStr(Rec.GetFilter("Global Dimension 1 Code"), 1, MaxStrLen(gICPartnerCodeParam));
        gProductCategoryParam := CopyStr(Rec.GetFilter("Global Dimension 2 Code"), 1, MaxStrLen(gProductCategoryParam));
        gEntityCodeParam := CopyStr(Rec.GetFilter("Source No."), 1, MaxStrLen(gEntityCodeParam));
        Rec.SetRange("Global Dimension 1 Code");
        Rec.SetRange("Global Dimension 2 Code");
        Rec.SetRange("Source No.");

        Rec.SetRange("Entry Type", Rec."Entry Type"::Purchase);

        // Resolve once which dimension "column" holds the IC Partner Code (invariant for the whole request).
        if gICPartnerCodeParam <> '' then begin
            lRec_Dimension.SetRange(Code, gICPartnerCodeParam);
            if lRec_Dimension.FindFirst() then begin
                lRec_GLSetup.Get();
                case lRec_Dimension.Code of
                    lRec_GLSetup."Global Dimension 1 Code":
                        begin
                            Rec.SetFilter("Global Dimension 1 Code", '<>%1', '');
                            gICDimFieldNo := 1;
                        end;
                    lRec_GLSetup."Global Dimension 2 Code":
                        begin
                            Rec.SetFilter("Global Dimension 2 Code", '<>%1', '');
                            gICDimFieldNo := 2;
                        end;
                    lRec_GLSetup."Shortcut Dimension 3 Code":
                        begin
                            Rec.SetFilter("Shortcut Dimension 3 Code", '<>%1', '');
                            gICDimFieldNo := 3;
                        end;
                    lRec_GLSetup."Shortcut Dimension 4 Code":
                        begin
                            Rec.SetFilter("Shortcut Dimension 4 Code", '<>%1', '');
                            gICDimFieldNo := 4;
                        end;
                    lRec_GLSetup."Shortcut Dimension 5 Code":
                        begin
                            Rec.SetFilter("Shortcut Dimension 5 Code", '<>%1', '');
                            gICDimFieldNo := 5;
                        end;
                    lRec_GLSetup."Shortcut Dimension 6 Code":
                        begin
                            Rec.SetFilter("Shortcut Dimension 6 Code", '<>%1', '');
                            gICDimFieldNo := 6;
                        end;
                    lRec_GLSetup."Shortcut Dimension 7 Code":
                        begin
                            Rec.SetFilter("Shortcut Dimension 7 Code", '<>%1', '');
                            gICDimFieldNo := 7;
                        end;
                    lRec_GLSetup."Shortcut Dimension 8 Code":
                        begin
                            Rec.SetFilter("Shortcut Dimension 8 Code", '<>%1', '');
                            gICDimFieldNo := 8;
                        end;
                end;
            end;
        end;

        // Resolve once which dimension "column" holds the Entity Code (invariant for the whole request).
        if gEntityCodeParam <> '' then begin
            lRec_Dimension.Reset();
            lRec_Dimension.SetRange(Code, gEntityCodeParam);
            if lRec_Dimension.FindFirst() then begin
                lRec_GLSetup.Get();
                case lRec_Dimension.Code of
                    lRec_GLSetup."Global Dimension 1 Code":
                        gEntityDimFieldNo := 1;
                    lRec_GLSetup."Global Dimension 2 Code":
                        gEntityDimFieldNo := 2;
                    lRec_GLSetup."Shortcut Dimension 3 Code":
                        gEntityDimFieldNo := 3;
                    lRec_GLSetup."Shortcut Dimension 4 Code":
                        gEntityDimFieldNo := 4;
                    lRec_GLSetup."Shortcut Dimension 5 Code":
                        gEntityDimFieldNo := 5;
                    lRec_GLSetup."Shortcut Dimension 6 Code":
                        gEntityDimFieldNo := 6;
                    lRec_GLSetup."Shortcut Dimension 7 Code":
                        gEntityDimFieldNo := 7;
                    lRec_GLSetup."Shortcut Dimension 8 Code":
                        gEntityDimFieldNo := 8;
                end;
            end;
        end;

        //Fiter Dimension Code Mapping <> ''
        FindDimensionMapping(gICPartnerCodeParam, gProductCategoryParam);
    end;

    trigger OnAfterGetRecord()
    var
        lRec_Item: Record Item;
        lRec_ValueEntries: Record "Value Entry";
    begin
        Clear(gICPartnerCode);
        Clear(gInvPostGroup);
        Clear(gInvtGLAccount);
        Clear(gEndingInvValue);
        clear(gUPIAmount);
        clear(gConsValueAmount);
        Clear(gUnitCost);
        Clear(gProductCategory);
        Clear(gEntity);
        Clear(gSalesAmtAct);
        Clear(gSalesAmtExp);
        Clear(gCostAmtAct);
        Clear(gCostAmtExp);
        Rec.CalcFields("Cost Amount (Actual)");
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
            gUPIAmount := gEndingInvValue - (gLastItemUnitCost * Rec."Remaining Quantity");
            gConsValueAmount := (gLastItemUnitCost * Rec."Remaining Quantity");
            // if Rec."Remaining Quantity" <> 0 then
            //     gUnitCost := gEndingInvValue / Rec."Remaining Quantity";
            lRec_ValueEntries.SetRange("Item Ledger Entry No.", Rec."Entry No.");
            if lRec_ValueEntries.FindSet() then begin
                lRec_ValueEntries.CalcSums("Cost Amount (Actual)");
                lRec_ValueEntries.CalcSums("Cost Amount (Expected)");
                lRec_ValueEntries.CalcSums("Sales Amount (Actual)");
                lRec_ValueEntries.CalcSums("Sales Amount (Expected)");
                if rec.Quantity <> 0 then
                    gEndingInvValue := (lRec_ValueEntries."Cost Amount (Actual)" * Rec."Remaining Quantity") / Rec.Quantity;
                gUnitCost := lRec_ValueEntries."Cost per Unit";
                gCostAmtAct := lRec_ValueEntries."Cost Amount (Actual)";
                gCostAmtExp := lRec_ValueEntries."Cost Amount (Expected)";
                gSalesAmtAct := lRec_ValueEntries."Sales Amount (Actual)";
                gSalesAmtExp := lRec_ValueEntries."Sales Amount (Expected)";
            end;
        end;
        gProductCategory := GetProductCategory(gProductMapping, Rec."Global Dimension 2 Code");

        //IC PARTNER CODE - only touch the resolved dimension column
        case gICDimFieldNo of
            1:
                gICPartnerCode := Rec."Global Dimension 1 Code";
            2:
                gICPartnerCode := Rec."Global Dimension 2 Code";
            3:
                begin
                    Rec.CalcFields("Shortcut Dimension 3 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 3 Code";
                end;
            4:
                begin
                    Rec.CalcFields("Shortcut Dimension 4 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 4 Code";
                end;
            5:
                begin
                    Rec.CalcFields("Shortcut Dimension 5 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 5 Code";
                end;
            6:
                begin
                    Rec.CalcFields("Shortcut Dimension 6 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 6 Code";
                end;
            7:
                begin
                    Rec.CalcFields("Shortcut Dimension 7 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 7 Code";
                end;
            8:
                begin
                    Rec.CalcFields("Shortcut Dimension 8 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 8 Code";
                end;
        end;
        //IC PARTNER CODE +

        //ENTITY - only touch the resolved dimension column
        case gEntityDimFieldNo of
            1:
                gEntity := Rec."Global Dimension 1 Code";
            2:
                gEntity := Rec."Global Dimension 2 Code";
            3:
                begin
                    Rec.CalcFields("Shortcut Dimension 3 Code");
                    gEntity := Rec."Shortcut Dimension 3 Code";
                end;
            4:
                begin
                    Rec.CalcFields("Shortcut Dimension 4 Code");
                    gEntity := Rec."Shortcut Dimension 4 Code";
                end;
            5:
                begin
                    Rec.CalcFields("Shortcut Dimension 5 Code");
                    gEntity := Rec."Shortcut Dimension 5 Code";
                end;
            6:
                begin
                    Rec.CalcFields("Shortcut Dimension 6 Code");
                    gEntity := Rec."Shortcut Dimension 6 Code";
                end;
            7:
                begin
                    Rec.CalcFields("Shortcut Dimension 7 Code");
                    gEntity := Rec."Shortcut Dimension 7 Code";
                end;
            8:
                begin
                    Rec.CalcFields("Shortcut Dimension 8 Code");
                    gEntity := Rec."Shortcut Dimension 8 Code";
                end;
        end;
        //ENTITY +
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

}
