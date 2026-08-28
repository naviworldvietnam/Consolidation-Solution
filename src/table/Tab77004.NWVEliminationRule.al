table 77004 "NWV Elimination Rule"
{
    Caption = 'Elimination Rule';
    DataClassification = CustomerContent;
    DrillDownPageId = "NWV Elimination Rules";
    LookupPageId = "NWV Elimination Rules";

    fields
    {
        field(1; Code; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[250])
        {
            Caption = 'Description';
        }
        field(3; "Effective Date"; Date)
        {
            Caption = 'Effective Date';
        }
        field(4; "Expiration Date"; Date)
        {
            Caption = 'Expiration Date';
        }
        field(5; "Calculation Period"; Option)
        {
            Caption = 'Calculation Period';
            InitValue = Month;
            OptionMembers = Day,Week,Month,Quarter,Year,"Accounting Period";
            OptionCaption = 'Day,Week,Month,Quarter,Year,Accounting Period';
        }
        field(6; "Matching Method"; Option)
        {
            Caption = 'Matching Method';
            InitValue = "Full Amount";
            OptionMembers = "Full Amount","Match Amount";
            OptionCaption = 'Full Amount,Match Amount';
        }
        field(7; UPI; Boolean)
        {
            Caption = 'UPI';
        }
        field(8; Active; Boolean)
        {
            Caption = 'Active';
            InitValue = true;
        }
        field(9; "Journal Template Name"; Code[20])
        {
            Caption = 'Journal Template Name';
            TableRelation = "Gen. Journal Template";

            trigger OnValidate()
            begin
                if "Journal Template Name" <> xRec."Journal Template Name" then
                    "Journal Batch Name" := '';
            end;
        }
        field(10; "Journal Batch Name"; Code[20])
        {
            Caption = 'Journal Batch Name';
            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = field("Journal Template Name"));
        }
        field(11; "Source Code"; Code[20])
        {
            Caption = 'Source Code';
            TableRelation = "Source Code";
        }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    var
        EliminationRuleLine: Record "NWV Elimination Rule Line";
        ElimSourceDim: Record "NWV Elim Source Dim";
        ElimDestDim: Record "NWV Elim Dest Dim";
    begin
        ElimSourceDim.SetRange("EL Code", Code);
        ElimSourceDim.DeleteAll();

        ElimDestDim.SetRange("EL Code", Code);
        ElimDestDim.DeleteAll();

        EliminationRuleLine.SetRange("EL Code", Code);
        EliminationRuleLine.DeleteAll();
    end;
}