page 77001 "NWV Investment List"
{
    ApplicationArea = All;
    Caption = 'Investment List';
    PageType = Worksheet;
    SourceTable = "NWV Investment";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(BU; Rec.BU)
                {
                    ToolTip = 'Specifies the value of the BU field.', Comment = '%';
                }
                field(Year; Rec.Year)
                {
                    ToolTip = 'Specifies the value of the Year field.', Comment = '%';
                }
                field(Currency; Rec.Currency)
                {
                    ToolTip = 'Specifies the value of the Currency field.', Comment = '%';
                }
                field("Status "; Rec."Status")
                {
                    ToolTip = 'Specifies the value of the Status field.', Comment = '%';
                }
                field("Opening (NCI)"; Rec."Opening (NCI)")
                {
                    ToolTip = 'Specifies the value of the Opening (NCI) field.', Comment = '%';
                }
                field("Investment Value"; Rec."Investment Value")
                {
                    ToolTip = 'Specifies the value of the Investment Value field.', Comment = '%';
                }
                field("Control Date Value"; Rec."Control Date Value")
                {
                    ToolTip = 'Specifies the value of the Control Date Value field.', Comment = '%';
                }
                field(Goodwill; Rec.Goodwill)
                {
                    ToolTip = 'Specifies the value of the Goodwill field.', Comment = '%';
                }
                field("Depreciation Goodwill"; Rec."Depreciation Goodwill")
                {
                    ToolTip = 'Specifies the value of the Goodwill field.', Comment = '%';
                }
                field("Closing Goodwill"; Rec."Closing Goodwill")
                {
                    ToolTip = 'Specifies the value of the Goodwill field.', Comment = '%';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Release)
            {
                ApplicationArea = All;
                Caption = 'Release';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = ReleaseDoc;

                trigger OnAction()
                begin
                    if Rec."Status" = rec.Status::Open then
                        Rec.Status := Rec.Status::Release;
                end;
            }
            action(Reopen)
            {
                ApplicationArea = All;
                Caption = 'Reopen';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = ReOpen;

                trigger OnAction()
                begin
                    if Rec."Status" = rec.Status::Release then
                        Rec.Status := Rec.Status::Open;
                end;
            }
        }

    }
}
