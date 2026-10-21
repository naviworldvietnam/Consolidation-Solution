page 77003 "NWV Elimination Rule Sub"
{
    ApplicationArea = All;
    Caption = 'Elimination Rule Lines';
    PageType = ListPart;
    SourceTable = "NWV Elimination Rule Line";
    DelayedInsert = true;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("EL Line No."; Rec."EL Line No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Elimination Method"; Rec."Elimination Method")
                {
                    ApplicationArea = All;
                }
                field("Source Account"; Rec."Source Account")
                {
                    ApplicationArea = All;
                }
                field("Account Specification"; Rec."Account Specification")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin

                        if Rec."Account Specification" = Rec."Account Specification"::Source then
                            Rec."Destination Account" := '';
                    end;
                }
                field("Destination Account"; Rec."Destination Account")
                {
                    ApplicationArea = All;
                    Enabled = Rec."Account Specification" <> Rec."Account Specification"::Source;
                }
                field("Dimension Specification"; Rec."Dimension Specification")
                {
                    ApplicationArea = All;
                }
                field("Fixed Amount"; Rec."Fixed Amount")
                {
                    ApplicationArea = All;
                }
                field("Currency Code"; Rec."Currency Code")
                {
                    ApplicationArea = All;
                }
                field("Posting Description"; Rec."Posting Description")
                {
                    ApplicationArea = All;
                }
                field("Posting Sign"; Rec."Posting Sign")
                {
                    ApplicationArea = All;
                }
                field("Matching Pair Line No."; Rec."Matching Pair Line No.")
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
            group(Navigate)
            {
                action("Elimination Source Dimensions")
                {
                    ApplicationArea = All;
                    Caption = 'Elimination Source Dimensions';
                    Image = Dimensions;
                    RunObject = Page "NWV Elim Source Dim";
                    RunPageLink = "EL Code" = field("EL Code"),
                        "EL Line No." = field("EL Line No.");
                }
                action("Elimination Destination Dimensions")
                {
                    ApplicationArea = All;
                    Caption = 'Elimination Destination Dimensions';
                    Image = Dimensions;
                    RunObject = Page "NWV Elim Dest Dim";
                    RunPageLink = "EL Code" = field("EL Code"),
                        "EL Line No." = field("EL Line No.");
                    // Enabled = Rec."Dimension Specification" <> Rec."Dimension Specification"::Source;
                }
            }
        }
    }
}