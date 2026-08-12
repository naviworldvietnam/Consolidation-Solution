page 50106 "NWV IC Inv. Valuation UPI"
{
    ApplicationArea = All;
    Caption = 'IC Inventory Valuation UPI';
    PageType = List;
    SourceTable = "NWV IC Inv. Valuation UPI";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }
                field("Business Unit Code"; Rec."Business Unit Code")
                {
                    ApplicationArea = All;
                }
                field("Inventory Posting Group"; Rec."Inventory Posting Group")
                {
                    ApplicationArea = All;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }
                field("Inventory G/L Account"; Rec."Inventory G/L Account")
                {
                    ApplicationArea = All;
                }
                field("IC Partner Code"; Rec."IC Partner Code")
                {
                    ApplicationArea = All;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }
                field("Ending Quantity"; Rec."Ending Quantity")
                {
                    ApplicationArea = All;
                }
                field("Ending Inventory Value"; Rec."Ending Inventory Value")
                {
                    ApplicationArea = All;
                }
                field("Unit Cost"; Rec."Unit Cost")
                {
                    ApplicationArea = All;
                }
                field("IC Sale Quantity"; Rec."IC Sale Quantity")
                {
                    ApplicationArea = All;
                }
                field("IC Cost Amount"; Rec."IC Cost Amount")
                {
                    ApplicationArea = All;
                }
                field("IC Unit Cost"; Rec."IC Unit Cost")
                {
                    ApplicationArea = All;
                }
                field("Consolidated Inventory Value"; Rec."Consolidated Inventory Value")
                {
                    ApplicationArea = All;
                }
                field("UPI Amount"; Rec."UPI Amount")
                {
                    ApplicationArea = All;
                }
                /* field("EL Code"; Rec."EL Code")
                {
                    ApplicationArea = All;
                }
                field("Dimension Set ID"; Rec."Dimension Set ID")
                {
                    ApplicationArea = All;
                } */
                field(Reversal; Rec.Reversal)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
