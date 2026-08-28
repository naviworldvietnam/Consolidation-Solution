pageextension 77002 "NWV User Setup" extends "User Setup"
{
    layout
    {
        addlast(Control1)
        {
            field("NWV Mod Elim"; Rec."NWV Mod Elim")
            {
                ApplicationArea = All;
            }
        }
    }
}
