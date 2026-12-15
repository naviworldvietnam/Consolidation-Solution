page 77014 "NWV Consol. Gross Margin"
{
    ApplicationArea = All;
    Caption = 'NWV Consol. Gross Margin';
    PageType = Worksheet;
    SourceTable = "NWV Consol Gross Margin";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the value of the Entry No. field.', Comment = '%';
                    Editable = false;
                }
                field("Business Unit Code"; Rec."Business Unit Code")
                {
                    ToolTip = 'Specifies the value of the Business Unit Code field.', Comment = '%';
                    Editable = false;
                }
                field(Year; Rec.Year)
                {
                    ToolTip = 'Specifies the value of the Year field.', Comment = '%';
                    Editable = false;
                }
                field(Month; Rec.Month)
                {
                    ToolTip = 'Specifies the value of the Month field.', Comment = '%';
                    Editable = false;
                }
                field("IC Partner Code"; Rec."IC Partner Code")
                {
                    ToolTip = 'Specifies the value of the IC Partner Code field.', Comment = '%';
                    Editable = false;
                }
                field("Product Category"; Rec."Product Category")
                {
                    ToolTip = 'Specifies the value of the Product Category field.', Comment = '%';
                    Editable = false;
                }
                field("COGS (LCY)"; Rec."COGS (LCY)")
                {
                    ToolTip = 'Specifies the value of the COGS (LCY) field.', Comment = '%';
                    Editable = false;
                }
                field("Revenue (LCY)"; Rec."Revenue (LCY)")
                {
                    ToolTip = 'Specifies the value of the Revenue (LCY) field.', Comment = '%';
                    Editable = false;
                }
                field("% GM"; Rec."% GM")
                {
                    ToolTip = 'Specifies the value of the % GM field.', Comment = '%';
                    Editable = false;
                }
                field("Custom % GM"; Rec."Custom % GM")
                {
                    ToolTip = 'Specifies the value of the Custom % GM field.', Comment = '%';
                }
                field(Note; Rec.Note)
                {
                    ToolTip = 'Specifies the value of the Note field.', Comment = '%';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CalcGrossAmt)
            {
                Caption = 'Calculate Gross Margin';
                RunObject = report "NWV Calculate Gross Margin";
            }
        }
    }
}
