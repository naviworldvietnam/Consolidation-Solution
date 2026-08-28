

tableextension 77000 "NWV User Setup" extends "User Setup"
{
    fields
    {
        field(50101; "NWV Mod Elim"; Boolean)
        {
            Caption = 'Allow to Modify Elimination Trans.';
            DataClassification = CustomerContent;
        }
    }
}
