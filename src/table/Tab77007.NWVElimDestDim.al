table 77007 "NWV Elim Dest Dim"
{
    Caption = 'Elimination Destination Dimension';
    DataClassification = CustomerContent;
    DrillDownPageId = "NWV Elim Dest Dim";
    LookupPageId = "NWV Elim Dest Dim";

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
            TableRelation = "NWV Elimination Rule Line"."EL Line No." where("EL Code" = field("EL Code"));
        }
        field(3; "Dimension Code"; Code[20])
        {
            Caption = 'Dimension Code';
            TableRelation = Dimension.Code;

            trigger OnValidate()
            begin
                if "Dimension Code" <> xRec."Dimension Code" then begin
                    "Dimension Value Code" := '';
                    "Dimension Value" := '';
                end;
            end;
        }
        field(4; "Dimension Value Code"; Code[20])
        {
            Caption = 'Dimension Value Code';
            TableRelation = "Dimension Value".Code where("Dimension Code" = field("Dimension Code"));

            trigger OnValidate()
            var
                DimensionValue: Record "Dimension Value";
            begin
                if "Dimension Value Code" = '' then begin
                    "Dimension Value" := '';
                    exit;
                end;

                if DimensionValue.Get("Dimension Code", "Dimension Value Code") then
                    "Dimension Value" := DimensionValue.Name
                else
                    "Dimension Value" := '';
            end;
        }
        field(5; "Dimension Value"; Text[50])
        {
            Caption = 'Dimension Value';
            Editable = false;
        }
        //NR01
        field(6; "Dimension Value Filter"; Text[250])
        {
            Caption = 'Dimension Value Filter';

            trigger OnValidate()
            var

            begin

            end;
        }
        //NR01 +
    }

    keys
    {
        key(PK; "EL Code", "EL Line No.", "Dimension Code", "Dimension Value Code")
        {
            Clustered = true;
        }
    }


    trigger Oninsert()
    Var
        eliminationRuleLine: Record "NWV Elimination Rule Line";
    begin
        IF eliminationRuleLine.Get("EL Code", "EL Code") then begin
            IF eliminationRuleLine."Dimension Specification" = eliminationRuleLine."Dimension Specification"::Source then
                Error('Dimension Specification is set to Source in Elimination Rule Line, cannot insert Elimination Destination Dimension.');
        end else
            Error('Elimination Rule Line not found.');
    end;
}
