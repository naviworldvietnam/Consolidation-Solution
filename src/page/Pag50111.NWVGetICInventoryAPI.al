page 50111 "NWV Get IC Inventory API"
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
    SourceTable = "Value Entry";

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
                field(locationcode; Rec."Location Code")
                {

                }
                field(icpartnercode; gICPartnerCode)
                {

                }
                field(productcategory; gProductCategory)
                {

                }
                field(itemno; Rec."Item No.")
                {

                }
                field(endingqty; gEndingInvValue)
                {

                }
                field(endingvalue; gEndingInvValue)
                {

                }
            }
        }
    }
    var
        gItemLedEntry: Record "Item Ledger Entry";
        gBU: Code[20];
        gICPartnerCode: Code[20];
        gProductCategory: Code[20];
        gEndingQty: Decimal;
        gEndingInvValue: Decimal;
}
