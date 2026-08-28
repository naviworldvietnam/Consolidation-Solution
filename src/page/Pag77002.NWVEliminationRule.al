page 77002 "NWV Elimination Rule"
{
    ApplicationArea = All;
    Caption = 'Elimination Rule';
    PageType = Card;
    SourceTable = "NWV Elimination Rule";
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
                field("Effective Date"; Rec."Effective Date")
                {
                    ApplicationArea = All;
                }
                field("Expiration Date"; Rec."Expiration Date")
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
                field(Active; Rec.Active)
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
                field("Source Code"; Rec."Source Code")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "NWV Elimination Rule Sub")
            {
                ApplicationArea = All;
                Caption = 'Lines';
                SubPageLink = "EL Code" = field(Code);
            }
        }
    }
}