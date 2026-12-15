page 77007 "NWV Elimination Entry"
{
    ApplicationArea = All;
    Caption = 'Elimination Entry';
    PageType = List;
    SourceTable = "NWV Elimination Entry";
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
                field("Elimination Line No."; Rec."Elimination Line No.")
                {
                    ApplicationArea = All;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }
                field("Elimination Code"; Rec."Elimination Code")
                {
                    ApplicationArea = All;
                }
                field("Calculation Period"; Rec."Calculation Period")
                {
                    ApplicationArea = All;
                }
                field("Matching Method"; Rec."Matching Method")
                {
                    ApplicationArea = All;
                }
                field(UPI; Rec.UPI)
                {
                    ApplicationArea = All;
                }
                field("Business Unit Code"; Rec."Business Unit Code")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("IC Partner Code"; Rec."IC Partner Code")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("G/L Account"; Rec."G/L Account")
                {
                    ApplicationArea = All;
                }
                field("Currency Code"; Rec."Currency Code")
                {
                    ApplicationArea = All;
                }
                field("EL Calculated Amount"; Rec."EL Calculated Amount")
                {
                    ApplicationArea = All;
                }
                field("EL Calculated Amount (LCY)"; Rec."EL Calculated Amount (LCY)")
                {
                    ApplicationArea = All;
                }
                field("Orginal Amount"; Rec."Orginal Amount")
                {
                    ApplicationArea = All;
                }
                field("Matching Pair Line No."; Rec."Matching Pair Line No.")
                {
                    ApplicationArea = All;
                }
                field("G/L Posted Amount"; Rec."G/L Posted Amount")
                {
                    ApplicationArea = All;
                }
                field("G/L Posted Amount (LCY)"; Rec."G/L Posted Amount (LCY)")
                {
                    ApplicationArea = All;
                }
                field("Dimension Set ID"; Rec."Dimension Set ID")
                {
                    ApplicationArea = All;
                }
                field(Reversal; Rec.Reversal)
                {
                    ApplicationArea = All;
                }
                field("Reversed By Entry"; Rec."Reversed By Entry")
                {
                    ApplicationArea = All;
                }
                field("Journal Template Name"; Rec."Journal Template Name")
                {
                    ApplicationArea = All;
                }
                field("Journal Batch Name"; Rec."Journal Batch Name")
                {
                    ApplicationArea = All;
                }
                field("Inserted to Journal"; Rec."Inserted to Journal")
                {
                    ApplicationArea = All;
                }
                field("Posted to G/L"; Rec."Posted to G/L")
                {
                    ApplicationArea = All;
                }
                field("Deleted from Journal"; Rec."Deleted from Journal")
                {
                    ApplicationArea = All;
                }
                field("Dimension 1 Code"; Rec."Dimension 1 Code")
                {
                    ApplicationArea = All;
                }
                field("Dimension 2 Code"; Rec."Dimension 2 Code")
                {
                    ApplicationArea = All;
                }
                // field("Dimension 3 Code"; Rec."Dimension 3 Code")
                // {
                //     ApplicationArea = All;
                // }
                // field("Dimension 4 Code"; Rec."Dimension 4 Code")
                // {
                //     ApplicationArea = All;
                // }
                // field("Dimension 5 Code"; Rec."Dimension 5 Code")
                // {
                //     ApplicationArea = All;
                // }
                // field("Dimension 6 Code"; Rec."Dimension 6 Code")
                // {
                //     ApplicationArea = All;
                // }
                // field("Dimension 7 Code"; Rec."Dimension 7 Code")
                // {
                //     ApplicationArea = All;
                // }
                // field("Dimension 8 Code"; Rec."Dimension 8 Code")
                // {
                //     ApplicationArea = All;
                // }
                field("Group Total"; Rec."Group Total")
                {
                    ApplicationArea = All;
                }
                field("Group Match Total"; Rec."Group Match Total")
                {
                    ApplicationArea = All;
                }
                field("Group Match Rem. Amt."; Rec."Group Match Rem. Amt.")
                {
                    ApplicationArea = All;
                }
                field("Match Amount"; Rec."Match Amount")
                {
                    ApplicationArea = All;
                }
                field("Residual Amount"; Rec."Residual Amount")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalculateElimination)
            {
                ApplicationArea = All;
                Caption = 'Calculate Elimination';
                Image = Calculate;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Report.RunModal(Report::"NWV Calculate Elimination", true, true);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
