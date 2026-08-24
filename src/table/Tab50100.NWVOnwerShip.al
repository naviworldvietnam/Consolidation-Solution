table 50100 "NWV % Onwer Ship"
{
    Caption = 'NWV % Onwer Ship';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Parent Entity"; Code[20])
        {
            Caption = 'Parent Entity';
            DataClassification = CustomerContent;
            TableRelation = "Business Unit".Code;
        }
        field(2; "Child Entity"; Code[20])
        {
            Caption = 'Child Entity';
            DataClassification = CustomerContent;
            TableRelation = "Business Unit".Code;
        }
        field(3; "Onwer Ship %"; Decimal)
        {
            Caption = 'Onwer Ship %';
            DecimalPlaces = 3;
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                If "Onwer Ship %" > 50 then
                    Control := true
                else
                    Control := false;
                "Minority Interest %" := 100 - "Onwer Ship %";
            end;
        }
        field(4; Control; Boolean)
        {
            Caption = 'Control';
            DataClassification = CustomerContent;
        }
        field(5; "Consolidate Method"; enum "NWV Consolidation Method")
        {
            Caption = 'Consolidate Method';
            DataClassification = CustomerContent;
        }
        field(6; "Minority Interest %"; Decimal)
        {
            DecimalPlaces = 3;
            Caption = 'Minority Interest %';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(7; "Lock"; Boolean)
        {
            Caption = 'Lock';
            DataClassification = CustomerContent;
        }
        field(8; "From Date"; Date)
        {
            Caption = 'From Date';
            DataClassification = CustomerContent;
        }
        field(12; "To Date"; Date)
        {
            Caption = 'To Date';
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Child Entity", "Parent Entity")
        {
            Clustered = true;
        }
    }
}
