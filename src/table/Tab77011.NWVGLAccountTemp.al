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
    }
    keys
    {
        key(PK; "No.", "Dimension Set ID")
        {
            Clustered = true;
        }
    }
}
