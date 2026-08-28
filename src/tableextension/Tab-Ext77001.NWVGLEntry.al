

tableextension 77001 "NWV G/L Entry" extends "G/L Entry"
{
    fields
    {
        field(50100; "NWV EL Code"; Code[20])
        {
            Caption = 'EL Code';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50101; "NWV EL Entry No."; Integer)
        {
            Caption = 'EL Entry No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50102; "NWV EL Source Code"; Code[20])
        {
            Caption = 'Source Code';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}
