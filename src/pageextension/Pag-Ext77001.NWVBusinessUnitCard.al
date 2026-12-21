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
                field("NWV IC Inventory Entry Nos."; Rec."NWV IC Inventory Entry Nos.")
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    ToolTip = 'Specifies the IC inventory Entry Nos. to retrieve, separated by |, comma, semicolon, space, or line break.';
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
    actions
    {
        addlast(Processing)
        {
            action("NWV Test Connection UPI")
            {
                ApplicationArea = All;
                Caption = 'Test Connection UPI';
                ToolTip = 'Tests the API Consolidate setup (Tenant ID, Client ID, Client Secret Key, API URL) by requesting an access token and calling the IC Inventory API.';
                Image = TestDatabase;

                trigger OnAction()
                begin
                    TestConnectionUPI();
                end;
            }
        }
    }

    var
        ClientSecretMask: Text;
        MissingSetupErr: Label 'The field %1 must be filled in on Business Unit %2. Please review the API Consolidate setup.', Comment = '%1 = Field caption, %2 = Business Unit Code';
        TokenFailedErr: Label 'Could not obtain an access token for Business Unit %1. Please review Tenant ID, Client ID, Client Secret Key and Redirect URL.\\Details: %2', Comment = '%1 = Business Unit Code, %2 = Error details';
        SendFailedErr: Label 'Could not connect to the API URL %1. Please review the API Get IC Inventory URL.\\Details: %2', Comment = '%1 = URL, %2 = Error details';
        HttpStatusErr: Label 'The API returned status %1 %2. Please review the API Consolidate setup (API URL, permissions of the Azure AD application in the target environment).\\Details: %3', Comment = '%1 = Status code, %2 = Reason phrase, %3 = Response body';
        InvalidJsonErr: Label 'The API responded but the response is not a valid IC Inventory JSON payload. Please review the API Get IC Inventory URL.';
        ConnectionSuccessMsg: Label 'Connection to the API Consolidate for Business Unit %1 succeeded.', Comment = '%1 = Business Unit Code';
        BCApiScopeTok: Label 'https://api.businesscentral.dynamics.com/.default', Locked = true;
        TokenUrlTok: Label 'https://login.microsoftonline.com/%1/oauth2/v2.0/token', Locked = true;

    local procedure TestConnectionUPI()
    var
        OAuth2: Codeunit OAuth2;
        HttpClient: HttpClient;
        RequestMsg: HttpRequestMessage;
        ResponseMsg: HttpResponseMessage;
        RequestHeaders: HttpHeaders;
        ResponseObject: JsonObject;
        ValueToken: JsonToken;
        Scopes: List of [Text];
        AccessToken: SecretText;
        Url: Text;
        ResponseText: Text;
    begin
        CheckSetupField(Rec."NWV API Get IC Inventory", Rec.FieldCaption("NWV API Get IC Inventory"));
        CheckSetupField(Rec."Tenant ID", Rec.FieldCaption("Tenant ID"));
        CheckSetupField(Rec."Client ID", Rec.FieldCaption("Client ID"));
        CheckSetupField(Rec."Client Secret Key", Rec.FieldCaption("Client Secret Key"));

        Scopes.Add(BCApiScopeTok);
        ClearLastError();
        if not OAuth2.AcquireTokenWithClientCredentials(
            Rec."Client ID",
            Rec."Client Secret Key",
            StrSubstNo(TokenUrlTok, Rec."Tenant ID"),
            Rec."Redirect URL",
            Scopes,
            AccessToken)
        then
            Error(TokenFailedErr, Rec.Code, GetLastErrorText());
        if AccessToken.IsEmpty() then
            Error(TokenFailedErr, Rec.Code, GetLastErrorText());

        Url := Rec."NWV API Get IC Inventory";
        if StrPos(Url, '?') > 0 then
            Url += '&$top=1'
        else
            Url += '?$top=1';

        RequestMsg.SetRequestUri(Url);
        RequestMsg.Method := 'GET';
        RequestMsg.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', SecretStrSubstNo('Bearer %1', AccessToken));

        ClearLastError();
        if not HttpClient.Send(RequestMsg, ResponseMsg) then
            Error(SendFailedErr, Rec."NWV API Get IC Inventory", GetLastErrorText());

        ResponseMsg.Content.ReadAs(ResponseText);
        if not ResponseMsg.IsSuccessStatusCode() then
            Error(HttpStatusErr, ResponseMsg.HttpStatusCode(), ResponseMsg.ReasonPhrase(), CopyStr(ResponseText, 1, 1024));

        if not ResponseObject.ReadFrom(ResponseText) then
            Error(InvalidJsonErr);
        if not ResponseObject.Get('value', ValueToken) then
            Error(InvalidJsonErr);
        if not ValueToken.IsArray() then
            Error(InvalidJsonErr);

        Message(ConnectionSuccessMsg, Rec.Code);
    end;

    local procedure CheckSetupField(FieldValue: Text; FieldCaption: Text)
    begin
        if FieldValue = '' then
            Error(MissingSetupErr, FieldCaption, Rec.Code);
    end;
}
