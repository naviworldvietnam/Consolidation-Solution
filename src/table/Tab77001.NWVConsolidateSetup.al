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


}
