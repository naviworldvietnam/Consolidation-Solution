table 77001 "NWV Consolidate Setup"
{
    Caption = 'Cosolidate Setup';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }
        field(2; "Product Category"; Code[20])
        {
            Caption = 'Product Category';
            TableRelation = Dimension.Code;
        }
        field(3; "IC Revenue"; Text[1024])
        {
            Caption = 'IC Revenue';
            DataClassification = CustomerContent;
        }
        field(4; "IC COGS"; Text[1024])
        {
            Caption = 'IC COGS';
            DataClassification = CustomerContent;
        }
        field(5; "NWV Elimination Diff."; Enum "NWV Elimination Diff.")
        {
            Caption = 'Elimination Difference';
            DataClassification = CustomerContent;
        }
        field(6; "NWV Diff. GL Account"; Code[20])

        {
            Caption = 'Difference GL Account';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No.";
        }
        field(7; "NWV UPI Calculation"; Enum "NWV UPI Calculation")
        {
            Caption = 'UPI Calculation';
            DataClassification = CustomerContent;
        }
        field(8; "NWV Cons. Trans. Method"; Enum "NWV Cons. Trans. Method")
        {
            Caption = 'Consol. Translation Method';
            DataClassification = CustomerContent;
        }
        field(25; "NWV Entity Code"; Code[20])
        {
            Caption = 'Entity Code';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;
        }
        field(26; "NWV IC Partner Code"; Code[20])
        {
            Caption = 'IC Partner Code';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;
        }
        field(27; "IC Valuation Import Nos."; Code[20])
        {
            Caption = 'IC Valuation Import Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        //NR01
        field(28; "NWV IC Pair Dimension"; Text[250])
        {
            Caption = 'IC Pair Dimension';
            DataClassification = CustomerContent;
            trigger OnLookup()
            begin
                LookupDimensionCodes("NWV IC Pair Dimension");
            end;
        }
        field(29; "NWV Calculate Dimension"; Text[250])
        {
            Caption = 'Calculate Dimension';
            DataClassification = CustomerContent;
            trigger OnLookup()
            begin
                LookupDimensionCodes("NWV Calculate Dimension");
            end;
        }
        field(30; "NWV Consol. Journal Dim."; Text[250])
        {
            Caption = 'Consol. Journal Dimension';
            DataClassification = CustomerContent;
            trigger OnLookup()
            begin
                LookupDimensionCodes("NWV Consol. Journal Dim.");
            end;
        }
        //NR01 +
        //NR05
        field(31; "NWV IC Inv. Calculdate"; Enum "NWV IC Inv. Calculate")
        {
            Caption = 'IC Inventory Calculatio';
            DataClassification = CustomerContent;
        }
        //NR05 +

        //NR07
        field(32; "NWV Auto Entity Dim. Update"; Boolean)
        {
            caption = 'Auto Entity Dimension Update';
            DataClassification = CustomerContent;
        }
        //NR07 +
        field(33; "NWV GM Calculation Type"; Option)
        {
            Caption = 'GM Calculation Type';
            DataClassification = CustomerContent;
            OptionMembers = "Month to Date","Year to Date";
        }
        field(34; "NWV Incl. Transfer/Posi. Adj."; Boolean)
        {
            Caption = 'Included Transfer, Positive Adjmt';
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
    procedure InsertIfNotExists()
    begin
        Reset();
        if not Get() then begin
            Init();
            Insert(true);
        end;
    end;

    local procedure LookupDimensionCodes(var DimensionField: Text[250])
    var
        Dimension: Record Dimension;
        DimensionList: Page "Dimensions";
        SelectedCodes: Text;
        DimSeparatorTok: Label '|', Locked = true;
    begin
        DimensionList.LookupMode(true);
        if DimensionList.RunModal() <> Action::LookupOK then
            exit;

        DimensionList.SetSelectionFilter(Dimension);
        if Dimension.FindSet() then
            repeat
                if SelectedCodes = '' then
                    SelectedCodes := Dimension.Code
                else
                    SelectedCodes += DimSeparatorTok + Dimension.Code;
            until Dimension.Next() = 0;

        DimensionField := CopyStr(SelectedCodes, 1, MaxStrLen(DimensionField));
    end;


}
