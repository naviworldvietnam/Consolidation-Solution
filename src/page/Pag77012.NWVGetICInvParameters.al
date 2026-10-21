page 77012 "NWV Get IC Inv. Parameters"
{
    ApplicationArea = All;
    Caption = 'Get IC Inventory Parameters';
    PageType = StandardDialog;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Caption = 'Filters';
                field(ToDate; ToDate)
                {
                    Caption = 'To Date';
                    ToolTip = 'Specifies the earliest posting date to include when retrieving IC inventory.';
                }
            }
        }
    }

    var
        ToDate: Date;
        ICPartnerCode: Code[20];
        ProductCategory: Code[20];

    procedure GetParameters(var pToDate: Date; var pICPartnerCode: Code[20]; var pProductCategory: Code[20]; var pEntityCode: Code[20]; var pEntryType: Enum "NWV IC Inv. Calculate")
    var
        lRec_ConsSetup: Record "NWV Consolidate Setup";
    begin
        pToDate := ToDate;

        if lRec_ConsSetup.Get() then begin
            pEntryType := lRec_ConsSetup."NWV IC Inv. Calculdate";
            if lRec_ConsSetup."NWV UPI Calculation" = lRec_ConsSetup."NWV UPI Calculation"::"IC Partner" then begin
                pICPartnerCode := lRec_ConsSetup."NWV IC Partner Code";
                pProductCategory := '';
                pEntityCode := lRec_ConsSetup."NWV Entity Code";
            end else begin
                pICPartnerCode := lRec_ConsSetup."NWV IC Partner Code";
                pProductCategory := lRec_ConsSetup."Product Category";
                pEntityCode := lRec_ConsSetup."NWV Entity Code";
            end;
        end;

    end;
}
