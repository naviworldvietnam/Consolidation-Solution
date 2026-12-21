table 77008 "NWV IC Inv. Valuation UPI"
{
    Caption = 'IC Inventory Valuation UPI';
    DataClassification = CustomerContent;
    DrillDownPageId = "NWV IC Inv. Valuation UPI";
    LookupPageId = "NWV IC Inv. Valuation UPI";

    fields
    {
        field(1; "Entry No."; Code[20])
        {
            Caption = 'Entry No.';
        }
        field(2; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
        }
        field(3; "Business Unit Code"; Code[20])
        {
            Caption = 'Business Unit Code';

        }
        field(4; "Inventory Posting Group"; Code[20])
        {
            Caption = 'Inventory Posting Group';

        }
        field(5; "Location Code"; Code[20])
        {
            Caption = 'Location Code';

        }
        field(6; "Inventory G/L Account"; Code[20])
        {
            Caption = 'Inventory G/L Account';

        }
        field(7; "IC Partner Code"; Code[20])
        {
            Caption = 'IC Partner Code';
        }
        field(8; "Item No."; Code[20])
        {
            Caption = 'Item No.';

        }
        field(9; "Ending Quantity"; Decimal)
        {
            Caption = 'Ending Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(10; "Ending Inventory Value"; Decimal)
        {
            Caption = 'Ending Inventory Value';
            DecimalPlaces = 0 : 0;
        }
        field(11; "Unit Cost"; Decimal)
        {
            Caption = 'Unit Cost';
            DecimalPlaces = 0 : 5;
        }
        field(12; "IC Sale Quantity"; Decimal)
        {
            Caption = 'IC Sale Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(13; "IC Cost Amount"; Decimal)
        {
            Caption = 'IC Cost Amount';
            DecimalPlaces = 0 : 0;
        }
        field(14; "IC Unit Cost"; Decimal)
        {
            Caption = 'IC Unit Cost';
            DecimalPlaces = 0 : 5;
        }
        field(15; "Consolidated Inventory Value"; Decimal)
        {
            Caption = 'Consolidated Inventory Value';
            DecimalPlaces = 0 : 0;
        }
        field(16; "UPI Amount"; Decimal)
        {
            Caption = 'UPI Amount';
            DecimalPlaces = 0 : 0;
        }
        field(17; Reversal; Boolean)
        {
            Caption = 'Reversal';
        }

        field(18; "Variant Code"; Code[10])
        {
            Caption = 'Variant Code';
        }
        field(19; "Consol-Inventory G/L Account"; Code[20])
        {
            Caption = 'Consol-Inventory G/L Account';
            TableRelation = "NWV Consol Invt. Posting Grp."."Inventory G/L Account";
        }
        field(20; "% GM"; Decimal)
        {
            Caption = '% GM';
            DecimalPlaces = 0 : 18;
        }
        field(21; "Product Category"; Code[20])
        {
            Caption = 'Product Category';
        }
        field(22; "Entry Type"; Text[100])
        {
            Caption = 'Entry Type';
        }
        field(23; "Entity"; Code[20])
        {
            Caption = 'Entity';
        }
        field(24; "Adjustment"; Code[20])
        {
            Caption = 'Adjustment';
        }
        //NR04
        field(25; "Description"; Text[250])
        {
            caption = 'Description';
        }
        field(26; "Quantity"; Decimal)
        {
            caption = 'Quantity';
        }
        field(27; "Cost Amount (Expected)"; Decimal)
        {
            caption = 'Cost Amount (Expected)';
        }
        field(28; "Cost Amount (Actual)"; Decimal)
        {
            caption = 'Cost Amount (Actual)';
        }
        field(29; "Sales Amount (Expected)"; Decimal)
        {
            caption = 'Sales Amount (Expected)';
        }
        field(30; "Sales Amount (Actual)"; Decimal)
        {
            caption = 'Sales Amount (Actual)';
        }
        field(31; "Automatic (Y/N)"; Boolean)
        {
            Caption = 'Automatic (Y/N)';
            InitValue = false;
            Editable = false;
        }
        //NR04 +
        field(32; "AVG Unit Cost"; Decimal)
        {
            Caption = 'Avg. UnitCost';
            DecimalPlaces = 0 : 2;
        }
        field(33; "AVG Cost Amount"; Decimal)
        {
            Caption = 'Avg. Cost Amount';
            DecimalPlaces = 0 : 2;
        }
        field(34; "Consolidation Date"; Date)
        {
            Caption = 'Consolidation Date';
        }
        field(35; "Get Type"; Option)
        {
            OptionMembers = "By Dim.","By Entry";
        }

    }


    keys
    {
        key(PK; "Entry No.", "Business Unit Code", "Consolidation Date")
        {
            Clustered = true;
        }
        key(KeyByRuleAndCriteria; "Posting Date", "Inventory G/L Account", "Business Unit Code")
        {
        }
    }

    trigger OnInsert()
    begin
        //NR07
        if (Rec.Entity = '') and (Rec."Business Unit Code" <> '') then begin
            Rec.Entity := Rec."Business Unit Code";
        end;
        //NR07 +
    end;
}
