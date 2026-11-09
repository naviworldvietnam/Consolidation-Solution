table 77011 "NWV GL Account Temp"
{
    Caption = 'NWV GL Account Temp';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
        }
        field(2; "Dimension Set ID"; Integer)
        {
            Caption = 'Dimension Set ID';
            DataClassification = CustomerContent;
        }
        field(3; "Dimension Code"; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(4; "Dimension Value Filter"; Text[250])
        {
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "No.", "Dimension Set ID")
        {
            Clustered = true;
        }
    }
}
