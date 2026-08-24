page 50109 "NWV Consol Invt. Posting Grp."
{
    ApplicationArea = All;
    Caption = 'Consol Inventory Posting Group';
    PageType = Worksheet;
    SourceTable = "NWV Consol Invt. Posting Grp.";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the value of the Code field.', Comment = '%';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                }
                field("Inventory G/L Account "; Rec."Inventory G/L Account ")
                {
                    ToolTip = 'Specifies the value of the Inventory G/L Account field.', Comment = '%';
                }
                field(Active; Rec.Active)
                {
                    ToolTip = 'Specifies the value of the Active field.', Comment = '%';
                }
            }
        }
    }
}
