tableextension 50103 "NWV Business Unit" extends "Business Unit"
{
    fields
    {
        field(50100; "NWV API Get IC Inventory"; Text[2048])
        {
            Caption = 'API Get IC Inventory';
            DataClassification = CustomerContent;
        }
        field(50101; "OAuth Client ID"; Text[100])
        {
            Caption = 'OAuth Client ID';
            DataClassification = CustomerContent;
        }
        field(50102; "OAuth Redirect URL"; Text[250])
        {
            Caption = 'OAuth Redirect URL';
            DataClassification = CustomerContent;
        }
    }
}
