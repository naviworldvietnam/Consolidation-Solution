page 50100 "NWV % Onwer Ship"
{
    ApplicationArea = All;
    Caption = '% Onwer Ship';
    PageType = Worksheet;
    SourceTable = "NWV % Onwer Ship";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Parent Entity"; Rec."Parent Entity")
                {
                    ApplicationArea = All;
                }
                field("Child Entity"; Rec."Child Entity")
                {
                    ToolTip = 'Specifies the value of the Child Entity field.', Comment = '%';
                }
                field("Onwer Ship %"; Rec."Onwer Ship %")
                {
                    ToolTip = 'Specifies the value of the Onwer Ship % field.', Comment = '%';
                }
                field(Control; Rec.Control)
                {
                    ToolTip = 'Specifies the value of the Control field.', Comment = '%';
                }
                field("Consolidate Method"; Rec."Consolidate Method")
                {
                    ToolTip = 'Specifies the value of the Consolidate Method field.', Comment = '%';
                }
                field("Minority Interest %"; Rec."Minority Interest %")
                {
                    ToolTip = 'Specifies the value of the Minority Interest % field.', Comment = '%';
                }
                field("From Date"; Rec."From Date")
                {
                    ToolTip = 'Specifies the value of the From Date field.', Comment = '%';
                }
                field("To Date"; Rec."To Date")
                {
                    ToolTip = 'Specifies the value of the To Date field.', Comment = '%';
                }
                field("Lock/Unlock"; Rec."Lock")
                {
                    ToolTip = 'Specifies the value of the Lock/Unlock field.', Comment = '%';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(LockUnlock)
            {
                ApplicationArea = All;
                Caption = 'Lock/Unblock';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Lock;

                trigger OnAction()
                begin
                    if Rec.Lock = true then
                        Rec.Lock := false
                    else
                        Rec.Lock := true;
                end;
            }
        }

    }
}
