table 50101 "NWV Consolidate Setup"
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
        field(26; "NWV IC Partner Code"; Code[20])
        {
            Caption = 'IC Partner Code';
            DataClassification = CustomerContent;
            TableRelation = Dimension.Code;
        }
        field(30; "OAuth Client ID"; Text[100])
        {
            Caption = 'OAuth Client ID';
            DataClassification = CustomerContent;
        }
        field(31; "OAuth Redirect URL"; Text[250])
        {
            Caption = 'OAuth Redirect URL';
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
}
