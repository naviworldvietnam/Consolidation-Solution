pageextension 77004 "NWV Consol. Winzard" extends "Consolidate Wizard"
{
    layout
    {
        addlast(CurrencyBusinessUnits)
        {
            field("NWV Equity Rate"; Rec."NWV Equity Rate")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field("NWV Composite Rate"; Rec."NWV Composite Rate")
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }
}
