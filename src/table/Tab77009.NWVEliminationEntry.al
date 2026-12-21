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
        field(25; "Orginal Dimension Set ID"; Integer)
        {
            Caption = 'Orginal Dimension Set ID';
        }
        field(30; "Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Dimension 1 Code';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(31; "Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,1,2';
            Caption = 'Dimension 2 Code';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(32; "Dimension 3 Code"; Code[20])
        {
            CaptionClass = '1,2,3';
            Caption = 'Dimension 3 Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                                    "Global Dimension No." = const(3)));
        }
        field(34; "Dimension 4 Code"; Code[20])
        {
            CaptionClass = '1,2,4';
            Caption = 'Dimension 4 Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                                    "Global Dimension No." = const(4)));
        }
        field(35; "Dimension 5 Code"; Code[20])
        {
            CaptionClass = '1,2,5';
            Caption = 'Dimension 5 Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                                    "Global Dimension No." = const(5)));
        }
        field(36; "Dimension 6 Code"; Code[20])
        {
            CaptionClass = '1,2,6';
            Caption = 'Dimension 6 Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                                    "Global Dimension No." = const(6)));
        }
        field(37; "Dimension 7 Code"; Code[20])
        {
            CaptionClass = '1,2,7';
            Caption = 'Dimension 7 Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                                    "Global Dimension No." = const(7)));
        }
        field(38; "Dimension 8 Code"; Code[20])
        {
            CaptionClass = '1,2,8';
            Caption = 'Dimension 8 Code';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                                    "Global Dimension No." = const(8)));
        }
        field(39; "Orginal Amount"; Decimal)
        {
            Caption = 'Original Amount';
            DataClassification = CustomerContent;
        }
        field(40; "Group Total"; Decimal)
        {
            Caption = 'Group Total Amt.';
            DataClassification = CustomerContent;
        }
        field(41; "Group Match Total"; Decimal)
        {
            Caption = 'Group Match Total Amt.';
            DataClassification = CustomerContent;
        }
        field(42; "Group Match Rem. Amt."; Decimal)
        {
            Caption = 'Group Match Rem. Amt.';
            DataClassification = CustomerContent;
        }
        field(43; "Residual Amount"; Decimal)
        {
            Caption = 'Residual Amount';
            DataClassification = CustomerContent;
        }
        field(44; "Match Amount"; Decimal)
        {
            Caption = 'Match Amount';
            DataClassification = CustomerContent;
        }
        field(45; "Source Entry No."; Integer)
        {
            DataClassification = CustomerContent;
        }
        field(46; "Original Sign"; Integer)
        {
            DataClassification = CustomerContent;
            Editable = false;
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
