page 50110 "Consolidate Setup"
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
            }
            group("API Authentication")
            {
                Caption = 'API Authentication';
                field("OAuth Client ID"; Rec."OAuth Client ID")
                {
                    ToolTip = 'Specifies the Azure AD application (client) ID used to authenticate against the business unit API.';
                }
                field("OAuth Redirect URL"; Rec."OAuth Redirect URL")
                {
                    ToolTip = 'Specifies the redirect URL registered for the Azure AD application used to authenticate against the business unit API.';
                }
            }


        }
    }
}
