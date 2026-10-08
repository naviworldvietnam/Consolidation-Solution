page 77004 "NWV Elim Source Dim"
{
    ApplicationArea = All;
    Caption = 'Elimination Source Dimensions';
    PageType = List;
    SourceTable = "NWV Elim Source Dim";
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
