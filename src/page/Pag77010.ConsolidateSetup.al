page 77010 "Consolidate Setup"
{
    ApplicationArea = All;
    Caption = 'Consolidate Setup';
    PageType = Card;
    SourceTable = "NWV Consolidate Setup";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(Consolidate)
            {
                Caption = 'Consolidate';
                field("NWV IC Partner Code"; Rec."NWV IC Partner Code")
                {
                    ToolTip = 'Specifies the value of the IC Partner Code field.', Comment = '%';
                }
                field("Product Category"; Rec."Product Category")
                {
                    ToolTip = 'Specifies the value of the Product Category field.', Comment = '%';
                }
            }
            group("%GM")
            {
                Caption = '% GM';
                field("IC Revenue"; Rec."IC Revenue")
                {
                    ToolTip = 'Specifies the value of the IC Revenue field.', Comment = '%';
                }
                field("IC COGS"; Rec."IC COGS")
                {
                    ToolTip = 'Specifies the value of the IC COGS field.', Comment = '%';
                }
            }


        }
    }


}
