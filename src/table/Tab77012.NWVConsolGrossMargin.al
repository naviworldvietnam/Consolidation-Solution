table 77012 "NWV Consol Gross Margin"
{
    Caption = 'NWV Consol Gross Margin';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Code[20])
        {
            Caption = 'Entry No.';
        }
        field(2; "Year"; Integer)
        {
            Caption = 'Year';
        }
        field(3; "Month"; Integer)
        {
            Caption = 'Month';
        }
        field(4; "Business Unit Code"; Code[20])
        {
            Caption = 'Business Unit Code';

        }
        field(45; "IC Partner Code"; Code[20])
        {
            Caption = 'IC Partner Code';
        }
        field(20; "% GM"; Decimal)
        {
            Caption = '% GM';
            DecimalPlaces = 2;
        }
        field(21; "Product Category"; Code[20])
        {
            Caption = 'Product Category';
        }
        field(22; "Revenue (LCY)"; Decimal)
        {
            caption = 'Revenue (LCY)';
        }
        field(23; "COGS (LCY)"; Decimal)
        {
            caption = 'COGS (LCY)';
        }
        field(25; "Custom % GM"; Decimal)
        {
            Caption = 'Custom % GM';
            DecimalPlaces = 0 : 18;
        }
        field(26; "Note"; Text[250])
        {
            Caption = 'Note';
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
