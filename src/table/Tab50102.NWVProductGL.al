table 50102 "NWV Consol Invt. Posting Grp."
{
    Caption = 'NWV Consol Invt. Posting Grp.';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Product Category"; Code[20])
        {
            Caption = 'Product Category';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code;
        }
        field(2; "Inventory G/L Account "; Code[20])
        {
            Caption = 'Inventory G/L Account ';
            DataClassification = CustomerContent;
            TableRelation = "G/L Account"."No.";
        }
        field(3; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(4; Active; Boolean)
        {
            Caption = 'Active';
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Product Category")
        {
            Clustered = true;
        }
    }
}
