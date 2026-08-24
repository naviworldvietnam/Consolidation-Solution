pageextension 50101 "NWV Business Unit Card" extends "Business Unit Card"
{
    layout
    {
        addlast(content)
        {
            group("API Consolidate")
            {
                Caption = 'API Authentication';
                field("NWV API Get IC Inventory"; Rec."NWV API Get IC Inventory")
                {
                    ApplicationArea = All;
                }
                field("OAuth Client ID"; Rec."OAuth Client ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Azure AD application (client) ID used to authenticate against the business unit API.';
                }
                field("OAuth Redirect URL"; Rec."OAuth Redirect URL")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the redirect URL registered for the Azure AD application used to authenticate against the business unit API.';
                }
            }
        }
    }
}
