table 77009 "NWV Elimination Entry"
{
    Caption = 'Elimination Entry';
    DataClassification = CustomerContent;
    DrillDownPageId = "NWV Elimination Entry";
    LookupPageId = "NWV Elimination Entry";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
        }
        field(3; "Elimination Code"; Code[20])
        {
            Caption = 'Elimination Code';
            TableRelation = "NWV Elimination Rule".Code;
        }
        field(33; "Elimination Line No."; Integer)
        {
            Caption = 'Elimination Line No.';
        }
        field(4; "Calculation Period"; Option)
        {
            Caption = 'Calculation Period';
            OptionMembers = Day,Week,Month,Quarter,Year,"Accounting Period";
            OptionCaption = 'Day,Week,Month,Quarter,Year,Accounting Period';
        }
        field(5; "Matching Method"; Option)
        {
            Caption = 'Matching Method';
            OptionMembers = "Full Amount","Match Amount";
            OptionCaption = 'Full Amount,Match Amount';
        }
        field(6; UPI; Boolean)
        {
            Caption = 'UPI';
        }
        field(7; "Business Unit Code"; Code[20])
        {
            Caption = 'Business Unit Code';
            TableRelation = "Business Unit".Code;
        }
        field(8; "IC Partner Code"; Code[20])
        {
            Caption = 'IC Partner Code';
        }
        field(9; "G/L Account"; Code[20])
        {
            Caption = 'G/L Account';
            TableRelation = "G/L Account"."No.";
        }
        field(10; "Currency Code"; Code[10])
        {
            Caption = 'Currency Code';
            TableRelation = Currency.Code;
        }
        field(11; "EL Calculated Amount"; Decimal)
        {
            Caption = 'EL Calculated Amount';
        }
        field(12; "EL Calculated Amount (LCY)"; Decimal)
        {
            Caption = 'EL Calculated Amount (LCY)';
        }
        field(13; "G/L Posted Amount"; Decimal)
        {
            Caption = 'G/L Posted Amount';
        }
        field(14; "G/L Posted Amount (LCY)"; Decimal)
        {
            Caption = 'G/L Posted Amount (LCY)';
        }
        field(15; "Dimension Set ID"; Integer)
        {
            Caption = 'Dimension Set ID';
            TableRelation = "Dimension Set Entry"."Dimension Set ID";
        }
        field(16; Reversal; Boolean)
        {
            Caption = 'Reversal';
        }
        field(17; "Reversed By Entry"; Integer)
        {
            Caption = 'Reversed By Entry';
            TableRelation = "NWV Elimination Entry"."Entry No.";
        }
        field(18; "Journal Template Name"; Code[20])
        {
            Caption = 'Journal Template Name';
            TableRelation = "Gen. Journal Template".Name;
        }
        field(19; "Journal Batch Name"; Code[20])
        {
            Caption = 'Journal Batch Name';
            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = field("Journal Template Name"));
        }
        field(20; "Inserted to Journal"; Boolean)
        {
            Caption = 'Inserted to Journal';
        }
        field(21; "Posted to G/L"; Boolean)
        {
            Caption = 'Posted to G/L';
        }
        field(22; "Deleted from Journal"; Boolean)
        {
            Caption = 'Deleted from Journal';
        }
        field(23; "Matching Pair Line No."; Integer)
        {
            Caption = 'Matching Pair Line No.';
        }
        field(24; "Is Diff. Amount"; Boolean)
        {
            Caption = 'Is Diff. Amount';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }

    trigger OnModify()
    begin
        CheckAllowModifyEliminationEntry();
    end;

    trigger OnDelete()
    begin
        CheckAllowModifyEliminationEntry();
    end;

    local procedure CheckAllowModifyEliminationEntry()
    var
        UserSetup: Record "User Setup";
    begin
        if not xRec."Inserted to Journal" then
            exit;

        if UserSetup.Get(UserId) then
            if UserSetup."NWV Mod Elim" then
                exit;

        Error('You are not allowed to modify or delete Elimination transactions.');
    end;
}
