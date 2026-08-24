page 50106 "NWV IC Inv. Valuation UPI"
{
    ApplicationArea = All;
    Caption = 'IC Inventory Valuation UPI';
    PageType = List;
    SourceTable = "NWV IC Inv. Valuation UPI";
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
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }
                field("Business Unit Code"; Rec."Business Unit Code")
                {
                    ApplicationArea = All;
                }
                field("Inventory Posting Group"; Rec."Inventory Posting Group")
                {
                    ApplicationArea = All;
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                }
                field("Inventory G/L Account"; Rec."Inventory G/L Account")
                {
                    ApplicationArea = All;
                }
                field("IC Partner Code"; Rec."IC Partner Code")
                {
                    ApplicationArea = All;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }
                field("Ending Quantity"; Rec."Ending Quantity")
                {
                    ApplicationArea = All;
                }
                field("Ending Inventory Value"; Rec."Ending Inventory Value")
                {
                    ApplicationArea = All;
                }
                field("Unit Cost"; Rec."Unit Cost")
                {
                    ApplicationArea = All;
                }
                field("IC Sale Quantity"; Rec."IC Sale Quantity")
                {
                    ApplicationArea = All;
                }
                field("IC Cost Amount"; Rec."IC Cost Amount")
                {
                    ApplicationArea = All;
                }
                field("IC Unit Cost"; Rec."IC Unit Cost")
                {
                    ApplicationArea = All;
                }
                field("Consolidated Inventory Value"; Rec."Consolidated Inventory Value")
                {
                    ApplicationArea = All;
                }
                field("UPI Amount"; Rec."UPI Amount")
                {
                    ApplicationArea = All;
                }
                /* field("EL Code"; Rec."EL Code")
                {
                    ApplicationArea = All;
                }
                field("Dimension Set ID"; Rec."Dimension Set ID")
                {
                    ApplicationArea = All;
                } */
                field(Reversal; Rec.Reversal)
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
            action(GetICInv)
            {
                Caption = 'Get IC Inventory';
                Image = Calls;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                begin
                    GetICInventory();
                    CurrPage.Update(false);
                end;
            }
            action(GetICInvTest)
            {
                Caption = 'Get IC Inventory (Test)';
                Image = TestReport;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                begin
                    GetICInventoryHardcoded();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        ConnectionFailedErr: Label 'Could not connect to the IC Inventory API for Business Unit %1 at %2.', Comment = '%1 = Business Unit Code, %2 = API URL';
        HttpErr: Label 'The IC Inventory API for Business Unit %1 returned an error. Status code: %2 %3.', Comment = '%1 = Business Unit Code, %2 = Status code, %3 = Reason phrase';
        InvalidResponseErr: Label 'The IC Inventory API for Business Unit %1 returned a response that could not be parsed as JSON.', Comment = '%1 = Business Unit Code';
        NoBusinessUnitErr: Label 'No Business Unit was selected.';
        MissingUrlErr: Label 'Business Unit %1 does not have an API Get IC Inventory URL configured.', Comment = '%1 = Business Unit Code';
        AuthErr: Label 'Could not authenticate against the API for Business Unit %1. %2', Comment = '%1 = Business Unit Code, %2 = Authentication error';
        ImportedMsg: Label '%1 IC inventory record(s) were imported from %2 Business Unit(s).', Comment = '%1 = Number of records imported, %2 = Number of Business Units';
        BCApiScopeTok: Label 'https://api.businesscentral.dynamics.com/.default', Locked = true;
        ApiPathTok: Label '/api/NWV/NWVCons/v1.0', Locked = true;

    local procedure GetICInventoryHardcoded()
    var
        Client: HttpClient;
        RequestMsg: HttpRequestMessage;
        ResponseMsg: HttpResponseMessage;
        RequestHeaders: HttpHeaders;
        ResponseText: Text;
        ResponseObject: JsonObject;
        ValueToken: JsonToken;
        ValueArray: JsonArray;
        LineToken: JsonToken;
        ImportedCount: Integer;
        Url: Text;
        AuthorizationHeader: Text;
    begin
        // TEST ONLY: hardcoded endpoint + authorization to validate the API call.
        // Replace the two values below with a real URL and a valid Authorization header.
        Url := 'https://api.businesscentral.dynamics.com/v2.0/48987b2b-9d93-4204-a7e4-f221ab46793f/SANBOX_AIG_CONSOL/api/NWV/NWVCons/v1.0/companies(64288a14-ed91-f011-b419-6045bd1d823c)/consGetICs';
        AuthorizationHeader := 'Bearer <paste-access-token-here>';

        RequestMsg.Method('GET');
        RequestMsg.SetRequestUri(Url);
        RequestMsg.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', AuthorizationHeader);
        RequestHeaders.Add('Accept', 'application/json');

        if not Client.Send(RequestMsg, ResponseMsg) then
            Error(ConnectionFailedErr, 'TEST', Url);

        if not ResponseMsg.IsSuccessStatusCode() then
            Error(HttpErr, 'TEST', ResponseMsg.HttpStatusCode(), ResponseMsg.ReasonPhrase());

        ResponseMsg.Content().ReadAs(ResponseText);

        if not ResponseObject.ReadFrom(ResponseText) then
            Error(InvalidResponseErr, 'TEST');

        if not ResponseObject.Get('value', ValueToken) then
            Error(InvalidResponseErr, 'TEST');

        ValueArray := ValueToken.AsArray();
        foreach LineToken in ValueArray do begin
            InsertValuationLine(LineToken.AsObject());
            ImportedCount += 1;
        end;

        Message(ImportedMsg, ImportedCount, 1);
    end;

    local procedure GetICInventory()
    var
        BusinessUnit: Record "Business Unit";
        BusinessUnitList: Page "Business Unit List";
        ImportedCount: Integer;
        BusinessUnitCount: Integer;
    begin
        BusinessUnitList.LookupMode(true);
        if BusinessUnitList.RunModal() <> Action::LookupOK then
            exit;

        BusinessUnitList.SetSelectionFilter(BusinessUnit);
        if not BusinessUnit.FindSet() then
            Error(NoBusinessUnitErr);

        repeat
            ImportedCount += ImportBusinessUnitInventory(BusinessUnit);
            BusinessUnitCount += 1;
        until BusinessUnit.Next() = 0;

        Message(ImportedMsg, ImportedCount, BusinessUnitCount);
    end;

    local procedure ImportBusinessUnitInventory(BusinessUnit: Record "Business Unit") ImportedCount: Integer
    var
        Client: HttpClient;
        RequestMsg: HttpRequestMessage;
        ResponseMsg: HttpResponseMessage;
        RequestHeaders: HttpHeaders;
        ResponseText: Text;
        ResponseObject: JsonObject;
        ValueToken: JsonToken;
        ValueArray: JsonArray;
        LineToken: JsonToken;
        Url: Text;
        AccessToken: SecretText;
    begin
        if BusinessUnit."NWV API Get IC Inventory" = '' then
            Error(MissingUrlErr, BusinessUnit.Code);

        Url := BuildApiUrl(BusinessUnit);
        AccessToken := GetAccessToken(BusinessUnit);

        RequestMsg.Method('GET');
        RequestMsg.SetRequestUri(Url);
        RequestMsg.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', SecretStrSubstNo('Bearer %1', AccessToken));

        if not Client.Send(RequestMsg, ResponseMsg) then
            Error(ConnectionFailedErr, BusinessUnit.Code, Url);

        if not ResponseMsg.IsSuccessStatusCode() then
            Error(HttpErr, BusinessUnit.Code, ResponseMsg.HttpStatusCode(), ResponseMsg.ReasonPhrase());

        ResponseMsg.Content().ReadAs(ResponseText);

        if not ResponseObject.ReadFrom(ResponseText) then
            Error(InvalidResponseErr, BusinessUnit.Code);

        if not ResponseObject.Get('value', ValueToken) then
            Error(InvalidResponseErr, BusinessUnit.Code);

        ValueArray := ValueToken.AsArray();
        foreach LineToken in ValueArray do begin
            InsertValuationLine(LineToken.AsObject());
            ImportedCount += 1;
        end;
    end;

    local procedure BuildApiUrl(BusinessUnit: Record "Business Unit") Url: Text
    var
        CompanyId: Text;
    begin
        Url := DelChr(BusinessUnit."NWV API Get IC Inventory", '>', '/') + ApiPathTok;
        if not IsNullGuid(BusinessUnit."External Company Id") then begin
            CompanyId := DelChr(LowerCase(Format(BusinessUnit."External Company Id")), '=', '{}');
            Url += StrSubstNo('/companies(%1)/consGetICs', CompanyId);
        end else
            Url += '/consGetICs';
    end;

    local procedure GetAccessToken(BusinessUnit: Record "Business Unit") AccessToken: SecretText
    var
        ConsolSetup: Record "NWV Consolidate Setup";
        OAuth2: Codeunit OAuth2;
        Scopes: List of [Text];
        EmptyClientSecret: SecretText;
        AuthorityUrl: Text;
        AuthError: Text;
    begin
        ConsolSetup.Get();
        ConsolSetup.TestField("OAuth Client ID");

        if IsNullGuid(BusinessUnit."AAD Tenant ID") then
            AuthorityUrl := 'https://login.microsoftonline.com/common'
        else
            AuthorityUrl := StrSubstNo('https://login.microsoftonline.com/%1', BusinessUnit."AAD Tenant ID");

        Scopes.Add(BCApiScopeTok);

        if not OAuth2.AcquireTokenByAuthorizationCode(
            ConsolSetup."OAuth Client ID",
            EmptyClientSecret,
            AuthorityUrl,
            ConsolSetup."OAuth Redirect URL",
            Scopes,
            Enum::"Prompt Interaction"::"Select Account",
            AccessToken,
            AuthError)
        then
            Error(AuthErr, BusinessUnit.Code, AuthError);

        if AccessToken.IsEmpty() then
            Error(AuthErr, BusinessUnit.Code, AuthError);
    end;

    local procedure InsertValuationLine(LineObject: JsonObject)
    var
        Valuation: Record "NWV IC Inv. Valuation UPI";
    begin
        Valuation.Init();
        Valuation."Business Unit Code" := CopyStr(GetJsonText(LineObject, 'bu'), 1, MaxStrLen(Valuation."Business Unit Code"));
        Valuation."Location Code" := CopyStr(GetJsonText(LineObject, 'locationcode'), 1, MaxStrLen(Valuation."Location Code"));
        Valuation."IC Partner Code" := CopyStr(GetJsonText(LineObject, 'icpartnercode'), 1, MaxStrLen(Valuation."IC Partner Code"));
        Valuation."Inventory Posting Group" := CopyStr(GetJsonText(LineObject, 'productcategory'), 1, MaxStrLen(Valuation."Inventory Posting Group"));
        Valuation."Item No." := CopyStr(GetJsonText(LineObject, 'itemno'), 1, MaxStrLen(Valuation."Item No."));
        Valuation."Ending Quantity" := GetJsonDecimal(LineObject, 'endingqty');
        Valuation."Ending Inventory Value" := GetJsonDecimal(LineObject, 'endingvalue');
        Valuation.Insert(true);
    end;

    local procedure GetJsonText(JObject: JsonObject; PropertyName: Text): Text
    var
        JToken: JsonToken;
    begin
        if not JObject.Get(PropertyName, JToken) then
            exit('');
        if JToken.AsValue().IsNull() then
            exit('');
        exit(JToken.AsValue().AsText());
    end;

    local procedure GetJsonDecimal(JObject: JsonObject; PropertyName: Text): Decimal
    var
        JToken: JsonToken;
    begin
        if not JObject.Get(PropertyName, JToken) then
            exit(0);
        if JToken.AsValue().IsNull() then
            exit(0);
        exit(JToken.AsValue().AsDecimal());
    end;
}
