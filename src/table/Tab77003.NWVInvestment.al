table 77003 "NWV Investment"
{
    Caption = 'NWV Investment';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; BU; Code[20])
        {
            Caption = 'BU';
            DataClassification = CustomerContent;
            TableRelation = "Business Unit".Code;
        }
        field(2; Year; Date)
        {
            Caption = 'Year';
            DataClassification = CustomerContent;
        }
        field(3; Currency; Code[10])
        {
            Caption = 'Currency';
            DataClassification = CustomerContent;
            TableRelation = Currency.Code;
        }
        field(4; "Investment Value"; Decimal)
        {
            Caption = 'Investment Value';
            DataClassification = CustomerContent;
            DecimalPlaces = 2;
            trigger OnValidate()
            begin
                CalculateGoodWill()
            end;
        }
        field(5; "Opening (NCI)"; Decimal)
        {
            Caption = 'Opening (NCI)';
            DataClassification = CustomerContent;
            DecimalPlaces = 2;
            trigger OnValidate()
            begin
                CalculateGoodWill()
            end;
        }
        field(6; "Control Date Value"; Decimal)
        {
            Caption = 'Control Date Value';
            DataClassification = CustomerContent;
            DecimalPlaces = 2;
            trigger OnValidate()
            begin
                CalculateGoodWill()
            end;
        }
        field(7; Goodwill; Decimal)
        {
            Caption = 'Goodwill';
            DataClassification = CustomerContent;
            DecimalPlaces = 2;
            // Editable = false;
        }
        field(8; "Status"; Enum "NWV Investment Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }
        field(9; "Depreciation Goodwill"; Decimal)
        {
            Caption = 'Depreciation Goodwill';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                "Closing Goodwill" := Goodwill - "Depreciation Goodwill";
            end;
        }
        field(10; "Closing Goodwill"; Decimal)
        {
            Caption = 'Closing Goodwill';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
    keys
    {
        key(PK; BU)
        {
            Clustered = true;
        }
    }

    local procedure CalculateGoodWill()
    begin
        Rec.Goodwill := ("Investment Value" + "Opening (NCI)") - "Control Date Value";
    end;
}
