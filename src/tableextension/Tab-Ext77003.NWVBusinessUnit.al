tableextension 77003 "NWV Business Unit" extends "Business Unit"
{
    fields
    {
        field(50100; "NWV API Get IC Inventory"; Text[2048])
        {
            Caption = 'API Get IC Inventory';
            DataClassification = CustomerContent;
        }
        field(50101; "Client ID"; Text[100])
        {
            Caption = 'Client ID';
            DataClassification = CustomerContent;
        }
        field(50102; "Redirect URL"; Text[250])
        {
            Caption = 'Redirect URL';
            DataClassification = CustomerContent;
        }
        field(50103; "Client Secret Key"; Text[250])
        {
            Caption = 'Client Secret Key';
            DataClassification = SystemMetadata;
            ExtendedDatatype = Masked;
        }
        field(50104; "Tenant ID"; Text[250])
        {
            Caption = 'Tenant ID';
            DataClassification = SystemMetadata;
        }
        field(50105; "NWV Equity Rate"; Decimal)
        {
            Caption = 'Equity Currency Factor';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 15;
        }
        field(50106; "NWV Composite Rate"; Decimal)
        {
            Caption = 'Composite Currency Factor';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 15;
        }
        field(50107; "NWV IC Inventory Entry Nos."; Text[2048])
        {
            Caption = 'IC Inventory Entry Nos.';
            DataClassification = CustomerContent;
        }


    }


}
