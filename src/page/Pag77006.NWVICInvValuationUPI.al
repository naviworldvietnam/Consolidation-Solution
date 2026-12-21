page 77006 "NWV IC Inv. Valuation UPI"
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
                field("Consolidation Date"; Rec."Consolidation Date")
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
                    Visible = true; //Not used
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
                field("Consol-Inventory G/L Account"; Rec."Consol-Inventory G/L Account")
                {
                    ApplicationArea = All;
                }
                field("% GM"; Rec."% GM")
                {
                    ApplicationArea = All;
                }
                field(Reversal; Rec.Reversal)
                {
                    ApplicationArea = All;
                }
                field("Product Category"; Rec."Product Category")
                {
                    ApplicationArea = All;
                }
                field(Entity; Rec.Entity)
                {
                    ApplicationArea = All;
                }
                field(Adjustment; Rec.Adjustment)
                {
                    ApplicationArea = All;
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ApplicationArea = All;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
                field("Cost Amount (Actual)"; Rec."Cost Amount (Actual)")
                {
                    ApplicationArea = All;
                }
                field("Cost Amount (Expected)"; Rec."Cost Amount (Expected)")
                {
                    ApplicationArea = All;
                }
                field("Sales Amount (Actual)"; Rec."Sales Amount (Actual)")
                {
                    ApplicationArea = All;
                }
                field("Sales Amount (Expected)"; Rec."Sales Amount (Expected)")
                {
                    ApplicationArea = All;
                }
                field("AVG Unit Cost"; Rec."AVG Unit Cost")
                {
                    ApplicationArea = All;
                }
                field("AVG Cost Amount"; Rec."AVG Cost Amount")
                {
                    ApplicationArea = All;
                }
                field("Get Type"; Rec."Get Type")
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

            action(GetICInvByEntry)
            {
                Caption = 'Get IC Inventory By Entry';
                Image = Calls;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                begin
                    GetICInventoryByEntry();
                    CurrPage.Update(false);
                end;
            }

            action(ImportFromExcel)
            {
                Caption = 'Import from Excel';
                Image = Import;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                begin
                    ImportValuationFromFile();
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
        MissingClientSecretErr: Label 'The OAuth Client Secret is not configured in the Consolidate Setup.';
        ImportedMsg: Label '%1 IC inventory record(s) were imported from %2 Business Unit(s).', Comment = '%1 = Number of records imported, %2 = Number of Business Units';
        MissingEntryNoErr: Label 'Business Unit %1 does not have any IC Inventory Entry No. configured.', Comment = '%1 = Business Unit Code';
        InvalidEntryNoErr: Label 'Business Unit %1 contains invalid IC Inventory Entry No. %2.', Comment = '%1 = Business Unit Code, %2 = Entry No.';
        BCApiScopeTok: Label 'https://api.businesscentral.dynamics.com/.default', Locked = true;
        ApiPathTok: Label '/api/NWV/NWVCons/v1.0', Locked = true;
        ProgressDialog: Dialog;
        ProgressMsg: Label 'Business Unit #1######################\Processing line #2###### of #3######', Comment = '#1 = Business Unit Code, #2 = Current line, #3 = Total lines';



    local procedure GetICInventory()
    var
        BusinessUnit: Record "Business Unit";
        BusinessUnitList: Page "Business Unit List";
        Parameters: Page "NWV Get IC Inv. Parameters";
        ImportedCount: Integer;
        BusinessUnitCount: Integer;
        CurrentImportedCount: Integer;
        Valuation: Record "NWV IC Inv. Valuation UPI";
        ToDate: Date;
        ICPartnerCode: Code[20];
        ProductCategory: Code[20];
        EntityCode: Code[20];
        EntryType: Enum "NWV IC Inv. Calculate";
        lRec_UserSetup: Record "User Setup";
        lLastMonth: Date;
        ConfirmDel: Label 'UPI data for Business Unit %1 on %2 already exists. Do you want to replace it?';
    begin
        BusinessUnitList.LookupMode(true);
        if BusinessUnitList.RunModal() <> Action::LookupOK then
            exit;

        BusinessUnitList.SetSelectionFilter(BusinessUnit);

        if Parameters.RunModal() <> Action::OK then
            exit;
        Parameters.GetParameters(ToDate, ICPartnerCode, ProductCategory, EntityCode, EntryType);
        lRec_UserSetup.Get(UserID);
        if (ToDate < lRec_UserSetup."Allow Posting From") or (ToDate > lRec_UserSetup."Allow Posting To") then
            Error('Posting Date is not within your range of allowed posting dates.');
        lLastMonth := CalcDate('<-CM-1D>', ToDate);

        if not BusinessUnit.FindSet() then
            Error(NoBusinessUnitErr);
        repeat
            Valuation.Reset();
            Valuation.SetFilter("Business Unit Code", BusinessUnit.Code);
            // Valuation.SetFilter("Posting Date", '<=%1', ToDate);
            Valuation.SetRange("Consolidation Date", ToDate);
            Valuation.SetRange("Get Type", Valuation."Get Type"::"By Dim.");
            if not Valuation.IsEmpty then
                if Confirm(StrSubstNo(ConfirmDel, BusinessUnit.Code, Format(ToDate))) then
                    Valuation.DeleteAll()
                else
                    exit;
            CurrentImportedCount := ImportBusinessUnitInventory(BusinessUnit, ToDate, ICPartnerCode, ProductCategory, EntityCode, EntryType);
            ImportedCount += CurrentImportedCount;
            if (EntryType = EntryType::"IC Purchases & Sales") or
                (EntryType = EntryType::"IC Purchases") then begin
                CurrentImportedCount := ImportBusinessUnitInventory(BusinessUnit, lLastMonth, ICPartnerCode, ProductCategory, EntityCode, EntryType::"Remaining IC Inventory");
                ImportedCount += CurrentImportedCount;
            end;
            BusinessUnitCount += 1;
        until BusinessUnit.Next() = 0;

        Message(ImportedMsg, ImportedCount, BusinessUnitCount);
    end;

    local procedure GetICInventoryByEntry()
    var
        BusinessUnit: Record "Business Unit";
        BusinessUnitList: Page "Business Unit List";
        Parameters: Page "NWV Get IC Inv. Parameters";
        ImportedCount: Integer;
        BusinessUnitCount: Integer;
        ToDate: Date;
        ICPartnerCode: Code[20];
        ProductCategory: Code[20];
        EntityCode: Code[20];
        EntryType: Enum "NWV IC Inv. Calculate";
        lRec_UserSetup: Record "User Setup";
    begin
        BusinessUnitList.LookupMode(true);
        if BusinessUnitList.RunModal() <> Action::LookupOK then
            exit;

        BusinessUnitList.SetSelectionFilter(BusinessUnit);

        if Parameters.RunModal() <> Action::OK then
            exit;

        Parameters.GetParameters(ToDate, ICPartnerCode, ProductCategory, EntityCode, EntryType);
        lRec_UserSetup.Get(UserID);
        if (ToDate < lRec_UserSetup."Allow Posting From") or (ToDate > lRec_UserSetup."Allow Posting To") then
            Error('Posting Date is not within your range of allowed posting dates.');

        if not BusinessUnit.FindSet() then
            Error(NoBusinessUnitErr);
        repeat
            ImportedCount += ImportBusinessUnitInventoryByEntry(BusinessUnit, ToDate);
            BusinessUnitCount += 1;
        until BusinessUnit.Next() = 0;

        Message(ImportedMsg, ImportedCount, BusinessUnitCount);
    end;

    local procedure ImportValuationFromFile()
    var
        OPMngt: Codeunit "NWV OP Mngt.";
        TempBlob: Codeunit "Temp Blob";
        ImportXmlPort: XmlPort "NWV Import IC Inv. Valuation";
        OutStr: OutStream;
        InStr: InStream;
    begin
        // An .xlsx file is a ZIP archive and cannot be fed directly to a VariableText
        // XmlPort. Read it through the Excel Buffer and convert it to TAB-separated
        // Unicode text first, then run the XmlPort against that text stream.
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        if not OPMngt.ConvertExcel2OutStreamUnicode(OutStr) then
            exit;

        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        ImportXmlPort.SetSource(InStr);
        ImportXmlPort.Import();
    end;

    local procedure ImportBusinessUnitInventory(BusinessUnit: Record "Business Unit"; pToDate: Date; pICPartnerCode: Code[20]; pProductCategory: Code[20]; pEntityCode: Code[20]; pEntryType: Enum "NWV IC Inv. Calculate"): Integer
    var
        HttpClient: HttpClient;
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
        LineNo: Integer;
        LineCount: Integer;
        ImportedCount: Integer;
    begin
        // Get OAuth token
        AccessToken := GetAccessToken(BusinessUnit);

        if AccessToken.IsEmpty() then
            Error('Failed to obtain access token.');

        Url := BusinessUnit."NWV API Get IC Inventory" + '/consGetICs' + BuildFilter(pToDate, pICPartnerCode, pProductCategory, pEntityCode, pEntryType);

        // Initialize the HTTP request
        RequestMsg.SetRequestUri(Url);
        RequestMsg.Method := 'GET';
        RequestMsg.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', SecretStrSubstNo('Bearer %1', AccessToken));

        // Send the HTTP request
        if HttpClient.Send(RequestMsg, ResponseMsg) then begin
            // Log the status code for debugging
            //Message('HTTP Status Code: %1', HttpResponseMessage.HttpStatusCode());

            if ResponseMsg.IsSuccessStatusCode() then begin
                ResponseMsg.Content.ReadAs(ResponseText);
                if not ResponseObject.ReadFrom(ResponseText) then
                    Error(InvalidResponseErr, BusinessUnit.Code);

                if not ResponseObject.Get('value', ValueToken) then
                    Error(InvalidResponseErr, BusinessUnit.Code);

                ValueArray := ValueToken.AsArray();
                LineCount := ValueArray.Count();
                ProgressDialog.Open(ProgressMsg);
                ProgressDialog.Update(1, BusinessUnit.Code);
                ProgressDialog.Update(3, LineCount);
                foreach LineToken in ValueArray do begin
                    LineNo += 1;
                    ProgressDialog.Update(2, LineNo);
                    InsertValuationLine(LineToken.AsObject(), BusinessUnit.Code, pToDate, false);
                    ImportedCount += 1;
                end;
                ProgressDialog.Close();
            end else begin
                // Here's where the error is reported
                ResponseMsg.Content.ReadAs(ResponseText);
                Error('Failed to get: %1 %2', ResponseMsg.HttpStatusCode(), ResponseText);
            end;
        end else
            Error('Failed to send HTTP request');

        exit(ImportedCount);
    end;

    local procedure ImportBusinessUnitInventoryByEntry(BusinessUnit: Record "Business Unit"; pToDate: Date): Integer
    var
        EntryNos: List of [Integer];
        EntryNo: Integer;
        AccessToken: SecretText;
        LineNo: Integer;
        ImportedCount: Integer;
    begin
        if BusinessUnit."NWV IC Inventory Entry Nos." = '' then
            Error(MissingEntryNoErr, BusinessUnit.Code);

        ParseEntryNos(BusinessUnit.Code, BusinessUnit."NWV IC Inventory Entry Nos.", EntryNos);
        AccessToken := GetAccessToken(BusinessUnit);
        if AccessToken.IsEmpty() then
            Error('Failed to obtain access token.');

        ProgressDialog.Open(ProgressMsg);
        ProgressDialog.Update(1, BusinessUnit.Code);
        ProgressDialog.Update(3, EntryNos.Count());
        foreach EntryNo in EntryNos do begin
            LineNo += 1;
            ProgressDialog.Update(2, LineNo);
            ImportedCount += ImportInventoryEntryByEntryNo(BusinessUnit, EntryNo, pToDate, AccessToken);
        end;
        ProgressDialog.Close();

        exit(ImportedCount);
    end;

    local procedure ImportInventoryEntryByEntryNo(BusinessUnit: Record "Business Unit"; EntryNo: Integer; pToDate: Date; AccessToken: SecretText): Integer
    var
        HttpClient: HttpClient;
        RequestMsg: HttpRequestMessage;
        ResponseMsg: HttpResponseMessage;
        RequestHeaders: HttpHeaders;
        ResponseText: Text;
        ResponseObject: JsonObject;
        ValueToken: JsonToken;
        ValueArray: JsonArray;
        LineToken: JsonToken;
        Url: Text;
        ImportedCount: Integer;
        DateFmt: Label '<Year4>-<Month,2>-<Day,2>';
    begin
        Url := BusinessUnit."NWV API Get IC Inventory" + '/nwvGetICByEntries?$filter=entryno%20eq%20' + Format(EntryNo, 0, 9);
        if pToDate <> 0D then
            Url += '%20and%20postingdate%20le%20' + Format(pToDate, 0, DateFmt);

        RequestMsg.SetRequestUri(Url);
        RequestMsg.Method := 'GET';
        RequestMsg.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', SecretStrSubstNo('Bearer %1', AccessToken));

        if not HttpClient.Send(RequestMsg, ResponseMsg) then
            Error(ConnectionFailedErr, BusinessUnit.Code, Url);

        ResponseMsg.Content.ReadAs(ResponseText);
        if not ResponseMsg.IsSuccessStatusCode() then
            Error(HttpErr, BusinessUnit.Code, ResponseMsg.HttpStatusCode(), ResponseMsg.ReasonPhrase());

        if not ResponseObject.ReadFrom(ResponseText) then
            Error(InvalidResponseErr, BusinessUnit.Code);
        if not ResponseObject.Get('value', ValueToken) then
            Error(InvalidResponseErr, BusinessUnit.Code);

        ValueArray := ValueToken.AsArray();
        foreach LineToken in ValueArray do begin
            InsertValuationLine(LineToken.AsObject(), BusinessUnit.Code, pToDate, true);
            ImportedCount += 1;
        end;

        exit(ImportedCount);
    end;

    local procedure BuildFilter(ToDate: Date; ICPartnerCode: Code[20]; ProductCategory: Code[20]; EntityCode: Code[20]; EntryType: Enum "NWV IC Inv. Calculate"): Text
    var
        FilterExpr: Text;
        DateFmt: Label '<Year4>-<Month,2>-<Day,2>';
        lRec_ConsSetup: Record "NWV Consolidate Setup";
    begin
        if ToDate <> 0D then
            FilterExpr := StrSubstNo('postingdate le %1', Format(ToDate, 0, DateFmt));

        if ICPartnerCode <> '' then begin
            if FilterExpr <> '' then
                FilterExpr += ' and ';
            FilterExpr += StrSubstNo('icpartnercodefilter eq ''%1''', ICPartnerCode);
        end;

        if ProductCategory <> '' then begin
            if FilterExpr <> '' then
                FilterExpr += ' and ';
            FilterExpr += StrSubstNo('productcatefilter eq ''%1''', ProductCategory);
        end;

        if EntityCode <> '' then begin
            if FilterExpr <> '' then
                FilterExpr += ' and ';
            FilterExpr += StrSubstNo('entityfilter eq ''%1''', EntityCode);
        end;
        lRec_ConsSetup.Get();
        case EntryType of
            EntryType::"Remaining IC Inventory":
                begin
                    if FilterExpr <> '' then
                        FilterExpr += ' and ';
                    if lRec_ConsSetup."NWV Incl. Transfer/Posi. Adj." then
                        FilterExpr += '(entrytype eq ''Purchase'' or entrytype eq ''Transfer'' or entrytype eq ''Positive Adjmt.'') and endingqty ne 0 and sourceType eq 0'
                    else
                        FilterExpr += 'entrytype eq ''Purchase'' and endingqty ne 0 and sourceType eq 0';
                end;
            EntryType::"IC Purchases":
                begin
                    if FilterExpr <> '' then
                        FilterExpr += ' and ';
                    if lRec_ConsSetup."NWV Incl. Transfer/Posi. Adj." then
                        FilterExpr += '(entrytype eq ''Purchase'' or entrytype eq ''Transfer'' or entrytype eq ''Positive Adjmt.'') and sourceType eq 1'
                    else
                        FilterExpr += 'entrytype eq ''Purchase'' and sourceType eq 1';
                end;
            EntryType::"IC Purchases & Sales":
                begin
                    if FilterExpr <> '' then
                        FilterExpr += ' and ';
                    if lRec_ConsSetup."NWV Incl. Transfer/Posi. Adj." then
                        FilterExpr += '(entrytype eq ''Purchase'' or entrytype eq ''Sale'' or entrytype eq ''Transfer'' or entrytype eq ''Positive Adjmt.'') and sourceType eq 2'
                    else
                        FilterExpr += '(entrytype eq ''Purchase'' or entrytype eq ''Sale'') and sourceType eq 2';
                end;
        end;

        if FilterExpr = '' then
            exit('');

        exit('?$filter=' + FilterExpr);
    end;

    local procedure ParseEntryNos(BusinessUnitCode: Code[20]; EntryNosText: Text; var EntryNos: List of [Integer])
    var
        RemainingText: Text;
        SeparatorPos: Integer;
        EntryNoText: Text;
        EntryNo: Integer;
        CarriageReturn: Char;
        LineFeed: Char;
    begin
        CarriageReturn := 13;
        LineFeed := 10;
        RemainingText := ConvertStr(
            EntryNosText,
            ',; ' + Format(CarriageReturn) + Format(LineFeed),
            '|||||');
        while RemainingText <> '' do begin
            SeparatorPos := StrPos(RemainingText, '|');
            if SeparatorPos = 0 then begin
                EntryNoText := RemainingText;
                RemainingText := '';
            end else begin
                EntryNoText := CopyStr(RemainingText, 1, SeparatorPos - 1);
                RemainingText := CopyStr(RemainingText, SeparatorPos + 1);
            end;

            EntryNoText := DelChr(EntryNoText);
            if EntryNoText = '' then
                continue;
            if not Evaluate(EntryNo, EntryNoText) or (EntryNo <= 0) then
                Error(InvalidEntryNoErr, BusinessUnitCode, EntryNoText);
            EntryNos.Add(EntryNo);
        end;

        if EntryNos.Count() = 0 then
            Error(MissingEntryNoErr, BusinessUnitCode);
    end;

    local procedure GetAccessToken(BusinessUnit: Record "Business Unit") AccessToken: SecretText
    var
        // ConsolSetup: Record "NWV Consolidate Setup";
        OAuth2: Codeunit OAuth2;
        Scopes: List of [Text];
        ClientSecret: SecretText;
        AuthorityUrl: Text;
        AuthError: Text;
        ClientId: Text;
        AccessTokenURL: Text;
    begin

        // 1. Define your authentication credentials
        AccessTokenURL := 'https://login.microsoftonline.com/' + BusinessUnit."Tenant ID" + '/oauth2/v2.0/token';

        // 2. Set the appropriate API scope
        Scopes.Add('https://api.businesscentral.dynamics.com/.default');

        // OAuth 2.0 Client Credentials grant (same as Postman: client id + client secret + scope .default).
        if not OAuth2.AcquireTokenWithClientCredentials(
            BusinessUnit."Client ID",
            BusinessUnit."Client Secret Key",
            AccessTokenURL,
            BusinessUnit."Redirect URL",
            Scopes,
            AccessToken)
        then
            Error(AuthErr, BusinessUnit.Code, AuthError);
    end;

    local procedure InsertValuationLine(LineObject: JsonObject; pBU: Code[20]; pToDate: Date; ByEntry: Boolean)
    var
        Valuation: Record "NWV IC Inv. Valuation UPI";
        ExistingValuation: Record "NWV IC Inv. Valuation UPI";
        lRec_ConsInvGroup: Record "NWV Consol Invt. Posting Grp.";
        lRec_GLEntries: Record "G/L Entry";
        lRec_ConsSetup: Record "NWV Consolidate Setup";

        lICRevenue_Amt: Decimal;
        lICCOGS_Amt: Decimal;
        StartDate: Date;
    begin
        StartDate := CalcDate('<-CM>', pToDate);
        lRec_ConsSetup.Get();
        Valuation.Init();

        Valuation."IC Partner Code" := CopyStr(GetJsonText(LineObject, 'icpartnercode'), 1, MaxStrLen(Valuation."IC Partner Code"));
        Valuation."Product Category" := CopyStr(GetJsonText(LineObject, 'productcategory'), 1, MaxStrLen(Valuation."Product Category"));
        Valuation."Entity" := CopyStr(GetJsonText(LineObject, 'entity'), 1, MaxStrLen(Valuation."Entity"));
        // if lRec_ConsSetup."NWV UPI Calculation" = lRec_ConsSetup."NWV UPI Calculation"::"IC Partner" then begin
        //     if (Valuation."IC Partner Code" = '') then
        //         exit;
        // end
        // else begin
        //     if (Valuation."IC Partner Code" = '') or (Valuation."Product Category" = '') then
        //         exit;
        // end;
        Valuation."Consolidation Date" := pToDate;
        Valuation."Entry No." := CopyStr(GetJsonText(LineObject, 'entryno'), 1, MaxStrLen(Valuation."Entry No."));
        Valuation."Business Unit Code" := CopyStr(pBU, 1, MaxStrLen(Valuation."Business Unit Code"));
        Valuation."Posting Date" := GetJsonDate(LineObject, 'postingdate');
        Valuation."Inventory G/L Account" := CopyStr(GetJsonText(LineObject, 'invtglaccount'), 1, MaxStrLen(Valuation."Inventory G/L Account"));
        Valuation."Inventory Posting Group" := CopyStr(GetJsonText(LineObject, 'inventorypostgroup'), 1, MaxStrLen(Valuation."Inventory Posting Group"));
        Valuation."Location Code" := CopyStr(GetJsonText(LineObject, 'locationcode'), 1, MaxStrLen(Valuation."Location Code"));

        Valuation."Item No." := CopyStr(GetJsonText(LineObject, 'itemno'), 1, MaxStrLen(Valuation."Item No."));
        Valuation."Ending Quantity" := GetJsonDecimal(LineObject, 'endingqty');
        Valuation."Ending Inventory Value" := GetJsonDecimal(LineObject, 'endingvalue');
        Valuation."Unit Cost" := GetJsonDecimal(LineObject, 'unitcost');

        Valuation."Consolidated Inventory Value" := GetJsonDecimal(LineObject, 'consvalueamount');
        Valuation."Entry Type" := CopyStr(GetJsonText(LineObject, 'entrytype'), 1, MaxStrLen(Valuation."Entry Type"));

        //NR04
        Valuation.Description := CopyStr(GetJsonText(LineObject, 'description'), 1, MaxStrLen(Valuation.Description));
        Valuation."Cost Amount (Actual)" := GetJsonDecimal(LineObject, 'costAmtAct');
        Valuation."Cost Amount (Expected)" := GetJsonDecimal(LineObject, 'costAmtExp');
        Valuation."Sales Amount (Actual)" := GetJsonDecimal(LineObject, 'salesAmtAct');
        Valuation."Sales Amount (Expected)" := GetJsonDecimal(LineObject, 'salesAmtExp');
        Valuation."Quantity" := GetJsonDecimal(LineObject, 'quantity');
        //NR04 +

        //hieu Nguyen update design 02/12/2026
        Valuation."AVG Unit Cost" := GetJsonDecimal(LineObject, 'avgunitcost');
        Valuation."AVG Cost Amount" := GetJsonDecimal(LineObject, 'avgcostamount');
        //

        //IC Revenue
        lRec_ConsSetup.TestField("IC Revenue");
        lRec_ConsSetup.TestField("IC COGS");
        Clear(lRec_GLEntries);
        lRec_GLEntries.SetLoadFields(Amount);
        if lRec_ConsSetup."NWV GM Calculation Type" = lRec_ConsSetup."NWV GM Calculation Type"::"Month to Date" then
            lRec_GLEntries.SetRange("Posting Date", StartDate, pToDate)
        else
            lRec_GLEntries.SetFilter("Posting Date", '<=%1', pToDate);
        lRec_GLEntries.SetFilter("G/L Account No.", lRec_ConsSetup."IC Revenue");
        lRec_GLEntries.SetRange("Global Dimension 1 Code", Valuation."Business Unit Code");
        lRec_GLEntries.SetRange("Business Unit Code", Valuation."IC Partner Code");
        if lRec_ConsSetup."NWV UPI Calculation" <> lRec_ConsSetup."NWV UPI Calculation"::"IC Partner" then
            lRec_GLEntries.SetRange("Global Dimension 2 Code", Valuation."Product Category");
        lRec_GLEntries.CalcSums(Amount);
        lICRevenue_Amt := Abs(lRec_GLEntries.Amount);
        //IC Revenue +

        //IC COGS
        Clear(lRec_GLEntries);
        lRec_GLEntries.SetLoadFields(Amount);
        if lRec_ConsSetup."NWV GM Calculation Type" = lRec_ConsSetup."NWV GM Calculation Type"::"Month to Date" then
            lRec_GLEntries.SetRange("Posting Date", StartDate, pToDate)
        else
            lRec_GLEntries.SetFilter("Posting Date", '<=%1', pToDate);
        lRec_GLEntries.SetFilter("G/L Account No.", lRec_ConsSetup."IC COGS");
        lRec_GLEntries.SetRange("Global Dimension 1 Code", Valuation."Business Unit Code");
        lRec_GLEntries.SetRange("Business Unit Code", Valuation."IC Partner Code");
        if lRec_ConsSetup."NWV UPI Calculation" <> lRec_ConsSetup."NWV UPI Calculation"::"IC Partner" then
            lRec_GLEntries.SetRange("Global Dimension 2 Code", Valuation."Product Category");
        lRec_GLEntries.CalcSums(Amount);
        lICCOGS_Amt := lRec_GLEntries.Amount;
        //IC COGS +


        if lICRevenue_Amt <> 0 then
            Valuation."% GM" := Round(((lICRevenue_Amt - lICCOGS_Amt) / lICRevenue_Amt) * 100, 0.01);

        // Valuation."UPI Amount" := Valuation."Ending Inventory Value" * (Valuation."% GM" / 100);
        //Chỉnh sửa theo design mới
        Valuation."UPI Amount" := Valuation."AVG Cost Amount" * (Valuation."% GM" / 100);

        if lRec_ConsInvGroup.Get(Valuation."Inventory Posting Group") then
            Valuation."Consol-Inventory G/L Account" := lRec_ConsInvGroup."Inventory G/L Account";
        // if Valuation."Product Category" <> '' then begin
        //     if lRec_ConsInvGroup.Get(Valuation."Product Category") then
        //         Valuation."Consol-Inventory G/L Account" := lRec_ConsInvGroup."Inventory G/L Account";
        // end;

        //Chỉnh sửa theo design mới +
        Valuation."Automatic (Y/N)" := true;
        if ByEntry then
            Valuation."Get Type" := Valuation."Get Type"::"By Entry"
        else
            Valuation."Get Type" := Valuation."Get Type"::"By Dim.";

        if ByEntry and
           ExistingValuation.Get(Valuation."Entry No.", Valuation."Business Unit Code", Valuation."Consolidation Date")
        then begin
            ExistingValuation.TransferFields(Valuation);
            ExistingValuation.Modify(true);
            Valuation := ExistingValuation;
        end else
            Valuation.Insert(true);
        ApplyCustomGrossMargin(Valuation);
    end;

    local procedure ApplyCustomGrossMargin(var Valuation: Record "NWV IC Inv. Valuation UPI")
    var
        GrossMargin: Record "NWV Consol Gross Margin";
        PreviousValuation: Record "NWV IC Inv. Valuation UPI";
    begin
        if Valuation."Posting Date" = 0D then
            exit;

        if Valuation."Get Type" = Valuation."Get Type"::"By Entry" then begin
            PreviousValuation.SetLoadFields("% GM");
            PreviousValuation.SetRange("Entry No.", Valuation."Entry No.");
            PreviousValuation.SetRange("Business Unit Code", Valuation."Business Unit Code");
            PreviousValuation.SetFilter("Consolidation Date", '<%1', Valuation."Consolidation Date");
            if PreviousValuation.FindLast() then begin
                Valuation."IC Partner Code" := PreviousValuation."IC Partner Code";
                Valuation."% GM" := PreviousValuation."% GM";
                Valuation."UPI Amount" := Valuation."Ending Inventory Value" * (Valuation."% GM" / 100);
                Valuation.Modify(true);
            end;
            exit;
        end;

        GrossMargin.SetLoadFields("Custom % GM");
        GrossMargin.SetRange(Year, Date2DMY(Valuation."Posting Date", 3));
        GrossMargin.SetRange(Month, Date2DMY(Valuation."Posting Date", 2));
        GrossMargin.SetRange("Business Unit Code", Valuation."Business Unit Code");
        GrossMargin.SetRange("IC Partner Code", Valuation."IC Partner Code");
        GrossMargin.SetRange("Product Category", Valuation."Product Category");
        GrossMargin.SetFilter("Custom % GM", '<>0');
        if GrossMargin.FindFirst() then begin
            Valuation."% GM" := GrossMargin."Custom % GM";
            Valuation."UPI Amount" := Valuation."Ending Inventory Value" * (Valuation."% GM" / 100);
            Valuation.Modify(true);
        end;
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

    local procedure GetJsonDate(JObject: JsonObject; PropertyName: Text): Date
    var
        JToken: JsonToken;
        DateText: Text;
        ResultDate: Date;
    begin
        if not JObject.Get(PropertyName, JToken) then
            exit(0D);
        if JToken.AsValue().IsNull() then
            exit(0D);

        DateText := JToken.AsValue().AsText();
        if DateText = '' then
            exit(0D);
        // Parse ISO 8601 date text (e.g. '2026-08-26'); fall back to session format.
        if Evaluate(ResultDate, DateText, 9) then
            exit(ResultDate);
        if Evaluate(ResultDate, DateText) then
            exit(ResultDate);
        exit(0D);
    end;
}
