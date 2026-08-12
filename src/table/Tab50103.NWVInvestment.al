table 50103 "NWV Investment"
{
    Caption = 'NWV Investment';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; BU; Code[20])
        {
            Caption = 'BU';
            DataClassification = CustomerContent;
        }
        field(2; Year; Integer)
        {
            Caption = 'Year';
            DataClassification = CustomerContent;
        }
        field(3; Period; Integer)
        {
            Caption = 'Period';
            DataClassification = CustomerContent;
        }
        field(4; "Investment Value"; Decimal)
        {
            Caption = 'Investment Value';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                CalculateGoodWill()
            end;
        }
        field(5; "Opening (NCI)"; Decimal)
        {
            Caption = 'Opening (NCI)';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                CalculateGoodWill()
            end;
        }
        field(6; "Control Date Value"; Decimal)
        {
            Caption = 'Control Date Value';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                CalculateGoodWill()
            end;
        }
        field(7; Goodwill; Decimal)
        {
            Caption = 'Goodwill';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(8; "Status"; Enum "NWV Investment Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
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
