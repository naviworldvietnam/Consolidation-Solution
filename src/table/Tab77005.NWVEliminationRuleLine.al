table 77005 "NWV Elimination Rule Line"
{
    Caption = 'Elimination Rule Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "EL Code"; Code[20])
        {
            Caption = 'EL Code';
            TableRelation = "NWV Elimination Rule".Code;
        }
        field(2; "EL Line No."; Integer)
        {
            Caption = 'EL Line No.';
        }
        field(3; "Elimination Method"; Enum "Elinimation Method")
        {
            Caption = 'Elimination Method';
        }
        field(4; "Source Account"; Code[20])
        {
            Caption = 'Source Account';
            // TableRelation = "G/L Account";
        }
        field(5; "Account Specification"; Option)
        {
            Caption = 'Account Specification';
            InitValue = Source;
            OptionMembers = Source,"User Specified";
            OptionCaption = 'Source,User Specified';
        }
        field(6; "Destination Account"; Code[20])
        {
            Caption = 'Destination Account';
            TableRelation = "G/L Account";
        }
        field(7; "Dimension Specification"; Option)
        {
            Caption = 'Dimension Specification';
            InitValue = Source;
            OptionMembers = Source,"User Specified";
            OptionCaption = 'Source,User Specified';
        }
        field(8; "Fixed Amount"; Decimal)
        {
            Caption = 'Fixed Amount';
        }
        field(9; "Currency Code"; Code[10])
        {
            Caption = 'Currency Code';
            TableRelation = Currency.Code;
        }
        field(10; "Posting Description"; Text[250])
        {
            Caption = 'Posting Description';
        }
        field(11; "Posting Sign"; Option)
        {
            Caption = 'Posting Sign';
            InitValue = "Reverse Sign";
            OptionMembers = "Reverse Sign","Original Sign";
            OptionCaption = 'Reverse Sign,Original Sign';
        }
        field(12; "Matching Pair Line No."; Integer)
        {
            Caption = 'Matching Pair Line No.';
        }
        //NR06
        field(13; "Use IC Inv. Actual Cost"; Boolean)
        {
            Caption = 'Use IC Inventory Actual Cost';
        }
        //NR06 +
    }

    keys
    {
        key(PK; "EL Code", "EL Line No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        if "EL Line No." = 0 then
            "EL Line No." := GetNextLineNo("EL Code");
    end;

    trigger OnDelete()
    var
        ElimSourceDim: Record "NWV Elim Source Dim";
        ElimDestDim: Record "NWV Elim Dest Dim";
    begin
        ElimSourceDim.SetRange("EL Code", "EL Code");
        ElimSourceDim.SetRange("EL Line No.", "EL Line No.");
        ElimSourceDim.DeleteAll();

        ElimDestDim.SetRange("EL Code", "EL Code");
        ElimDestDim.SetRange("EL Line No.", "EL Line No.");
        ElimDestDim.DeleteAll();
    end;

    procedure GetNextLineNo(ElCode: Code[20]): Integer
    var
        EliminationRuleLine: Record "NWV Elimination Rule Line";
    begin
        EliminationRuleLine.SetRange("EL Code", ElCode);
        EliminationRuleLine.SetCurrentKey("EL Code", "EL Line No.");
        EliminationRuleLine.SetAscending("EL Line No.", false);
        if EliminationRuleLine.FindFirst() then
            exit(EliminationRuleLine."EL Line No." + 10000);

        exit(10000);
    end;
}