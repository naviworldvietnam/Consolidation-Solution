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
                field("NWV Entity Code"; Rec."NWV Entity Code")
                {

                }
                field("NWV Auto Entity Dim. Update"; Rec."NWV Auto Entity Dim. Update")
                {
                    ApplicationArea = All;
                }
                field("NWV Cons. Trans. Method"; Rec."NWV Cons. Trans. Method")
                {

                }
                field("NWV IC Inv. Calculdate"; Rec."NWV IC Inv. Calculdate")
                {
                    ApplicationArea = All;
                }
                field("NWV IC Pair Dimension"; Rec."NWV IC Pair Dimension")
                {

                }
                field("NWV Calculate Dimension"; Rec."NWV Calculate Dimension")
                {

                }
                field("NWV Consol. Journal Dim."; Rec."NWV Consol. Journal Dim.")
                {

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
                field("NWV GM Calculation Type"; Rec."NWV GM Calculation Type")
                {
                    ApplicationArea = All;
                }
                field("NWV Incl. Transfer/Posi. Adj."; Rec."NWV Incl. Transfer/Posi. Adj.")
                {
                    ApplicationArea = All;
                }
            }

            group(Numbering)
            {
                Caption = 'Numbering';
                field("IC Valuation Import Nos."; Rec."IC Valuation Import Nos.")
                {
                    ToolTip = 'Specifies the No. Series used to generate Entry No. values (prefixed with EXT) when importing IC Inventory Valuation data from Excel.';
                }
            }
            group(EliminationDiff)
            {
                Caption = 'Elimination Difference';
                field("NWV Elimination Diff."; Rec."NWV Elimination Diff.")
                {

                }
                field("NWV Diff. GL Account"; Rec."NWV Diff. GL Account")
                {

                }
                field("NWV UPI Calculation"; Rec."NWV UPI Calculation")
                {

                }
            }
        }
    }


}
