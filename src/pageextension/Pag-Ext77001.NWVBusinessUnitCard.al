pageextension 77001 "NWV Business Unit Card" extends "Business Unit Card"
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
                field("Tenant ID"; Rec."Tenant ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Tenant ID used to authenticate against the business unit API.';
                }
                field("Client ID"; Rec."Client ID")
                {
                    ApplicationArea = All;
                }
                field("Client Secret Key"; Rec."Client Secret Key")
                {
                    ApplicationArea = All;
                }
                field("Redirect URL"; Rec."Redirect URL")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the redirect URL registered for the Azure AD application used to authenticate against the business unit API.';
                }
            }
        }
    }
    var
        ClientSecretMask: Text;
}
