page 77005 "NWV Elim Dest Dim"
{
    ApplicationArea = All;
    Caption = 'Elimination Destination Dimensions';
    PageType = List;
    SourceTable = "NWV Elim Dest Dim";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("EL Code"; Rec."EL Code")
                {
                    ApplicationArea = All;
                }
                field("EL Line No."; Rec."EL Line No.")
                {
                    ApplicationArea = All;
                }
                field("Dimension Code"; Rec."Dimension Code")
                {
                    ApplicationArea = All;
                }
                field("Dimension Value Code"; Rec."Dimension Value Code")
                {
                    ApplicationArea = All;
                    Visible = true;
                }
                field("Dimension Value Filter"; Rec."Dimension Value Filter")
                {
                    ApplicationArea = All;
                }
                field("Dimension Value"; Rec."Dimension Value")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
