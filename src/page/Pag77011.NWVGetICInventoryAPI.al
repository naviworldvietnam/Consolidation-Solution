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
                field(icpartnercodefilter; Rec."Global Dimension 1 Code")
                {
                    Caption = 'IC Partner Code Filter';
                }
                field(productcatefilter; Rec."Global Dimension 2 Code")
                {
                    Caption = 'Product Category Filter';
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

    trigger OnOpenPage()
    var

    begin


        gICPartnerCodeParam := CopyStr(Rec.GetFilter("Global Dimension 1 Code"), 1, MaxStrLen(gICPartnerCodeParam));
        gProductCategoryParam := CopyStr(Rec.GetFilter("Global Dimension 2 Code"), 1, MaxStrLen(gProductCategoryParam));
        Rec.SetRange("Global Dimension 1 Code");
        Rec.SetRange("Global Dimension 2 Code");

        Rec.SetRange("Entry Type", Rec."Entry Type"::Purchase);
        //Fiter Dimension Code Mapping <> ''
        FindDimensionMapping(gICPartnerCodeParam, gProductCategoryParam);
    end;

    trigger OnAfterGetRecord()
    var
        lRec_Item: Record Item;
        InvenPostingSetup: Record "Inventory Posting Setup";
        lRec_Dimension: Record Dimension;
        lRec_GLSetup: Record "General Ledger Setup";
    begin
        Clear(gICPartnerCode);
        Clear(gInvPostGroup);
        Clear(gInvtGLAccount);
        Clear(gEndingInvValue);
        clear(gUPIAmount);
        clear(gConsValueAmount);
        Clear(gUnitCost);
        Clear(gProductCategory);
        Clear(gICPartnerCode);
        Rec.CalcFields("Cost Amount (Actual)");
        gEndingInvValue := Rec."Cost Amount (Actual)";

        // gICPartnerCode := GetICPartnerCode();
        if lRec_Item.Get(Rec."Item No.") then begin
            gInvPostGroup := lRec_Item."Inventory Posting Group";
            // InvenPostingSetup.Get(Rec."Location Code", lRec_Item."Inventory Posting Group");
            // gInvtGLAccount := InvenPostingSetup."Inventory Account";
            gUPIAmount := gEndingInvValue - (lRec_Item."Unit Cost" * Rec."Remaining Quantity");
            gConsValueAmount := (lRec_Item."Unit Cost" * Rec."Remaining Quantity");
            if REc."Remaining Quantity" <> 0 then
                gUnitCost := gEndingInvValue / Rec."Remaining Quantity";
        end;
        gProductCategory := GetProductCategory(gProductMapping, Rec."Global Dimension 2 Code");

        //IC PARTNER CODE
        if gICPartnerCodeParam <> '' then begin
            lRec_Dimension.SetRange(Code, gICPartnerCodeParam);
            if lRec_Dimension.FindFirst() then begin
                lRec_GLSetup.Get();
                if lRec_GLSetup."Global Dimension 1 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Global Dimension 1 Code");
                    gICPartnerCode := Rec."Global Dimension 1 Code";
                end;
                if lRec_GLSetup."Global Dimension 2 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Global Dimension 2 Code");
                    gICPartnerCode := Rec."Global Dimension 2 Code";
                end;
                if lRec_GLSetup."Shortcut Dimension 3 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Shortcut Dimension 3 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 3 Code";
                end;
                if lRec_GLSetup."Shortcut Dimension 4 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Shortcut Dimension 4 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 4 Code";
                end;
                if lRec_GLSetup."Shortcut Dimension 5 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Shortcut Dimension 5 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 5 Code";
                end;
                if lRec_GLSetup."Shortcut Dimension 6 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Shortcut Dimension 6 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 6 Code";
                end;
                if lRec_GLSetup."Shortcut Dimension 7 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Shortcut Dimension 7 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 7 Code";
                end;
                if lRec_GLSetup."Shortcut Dimension 8 Code" = lRec_Dimension.Code then begin
                    Rec.CalcFields("Shortcut Dimension 8 Code");
                    gICPartnerCode := Rec."Shortcut Dimension 8 Code";
                end;
            end;
        end;
        //IC PARTNER CODE +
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
                    gICCodeMapping := lRec_Dimension.Code;
                end;
            end;
        end;
        //PROD CATEGORY +

    end;

}
