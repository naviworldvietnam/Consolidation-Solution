xmlport 77001 "NWV Import IC Inv. Valuation"
{
    Caption = 'Import IC Inventory Valuation UPI';
    Direction = Import;
    FieldSeparator = '<TAB>';
    Format = VariableText;
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(FileRoot)
        {
            tableelement(Integer; Integer)
            {
                AutoReplace = false;
                AutoSave = false;
                AutoUpdate = false;
                XmlName = 'DummyTable';
                SourceTableView = sorting(Number);

                textelement(Field1)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[1] := Field1;
                    end;
                }
                textelement(Field2)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[2] := Field2;
                    end;
                }
                textelement(Field3)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[3] := Field3;
                    end;
                }
                textelement(Field4)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[4] := Field4;
                    end;
                }
                textelement(Field5)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[5] := Field5;
                    end;
                }
                textelement(Field6)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[6] := Field6;
                    end;
                }
                textelement(Field7)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[7] := Field7;
                    end;
                }
                textelement(Field8)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[8] := Field8;
                    end;
                }
                textelement(Field9)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[9] := Field9;
                    end;
                }
                textelement(Field10)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[10] := Field10;
                    end;
                }
                textelement(Field11)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[11] := Field11;
                    end;
                }
                textelement(Field12)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[12] := Field12;
                    end;
                }
                textelement(Field13)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[13] := Field13;
                    end;
                }
                textelement(Field14)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[14] := Field14;
                    end;
                }
                textelement(Field15)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[15] := Field15;
                    end;
                }
                textelement(Field16)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[16] := Field16;
                    end;
                }
                textelement(Field17)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[17] := Field17;
                    end;
                }
                textelement(Field18)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[18] := Field18;
                    end;
                }
                textelement(Field19)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[19] := Field19;
                    end;
                }
                textelement(Field20)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[20] := Field20;
                    end;
                }
                textelement(Field21)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[21] := Field21;
                    end;
                }
                textelement(Field22)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        atxtFieldData[22] := Field22;
                    end;
                }

                trigger OnBeforeInsertRecord()
                begin
                    nRecNum += 1;
                    dlgProgress.Update(1, nRecNum);
                    ProcessLine();
                    ClearFields();
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        dlgProgress.Open(tcProgress);
        nRecNum := 0;
        nInsertedCount := 0;
        nFileFldCount := 0;
        bGotHeadings := false;
        RecRef.Open(Database::"NWV IC Inv. Valuation UPI");
        ConsSetup.Get();
        ConsSetup.TestField("IC Valuation Import Nos.");
    end;

    trigger OnPostXmlPort()
    begin
        if RecRef.Number <> 0 then
            RecRef.Close();
        dlgProgress.Close();
        Message(tcComplete, nInsertedCount);
    end;

    var
        atxtFieldData: array[22] of Text;
        anFieldNo: array[22] of Integer;
        RecRef: RecordRef;
        ConsSetup: Record "NWV Consolidate Setup";
        nFileFldCount: Integer;
        bGotHeadings: Boolean;
        nRecNum: Integer;
        nInsertedCount: Integer;
        dlgProgress: Dialog;
        tcProgress: Label 'Importing Record #1######';
        tcComplete: Label 'Import complete. %1 record(s) imported.', Comment = '%1 = Number of records imported';
        tcMissingFieldErr: Label 'Column "%1" does not match any field in table %2.', Comment = '%1 = Column header, %2 = Table caption';

    local procedure ProcessLine()
    begin
        // First non-empty row = column headings -> build the column-to-field map.
        if not bGotHeadings then begin
            MapHeadings();
            bGotHeadings := true;
            exit;
        end;

        // Skip completely empty lines.
        if IsEmptyLine() then
            exit;

        PopulateAndInsert();
    end;

    local procedure MapHeadings()
    var
        lFieldRef: FieldRef;
        lColIndex: Integer;
        lFldIndex: Integer;
        lFieldCount: Integer;
        lHeader: Text;
        lFound: Boolean;
    begin
        lFieldCount := RecRef.FieldCount();
        nFileFldCount := 0;

        for lColIndex := 1 to ArrayLen(atxtFieldData) do begin
            lHeader := DelChr(atxtFieldData[lColIndex], '<>', ' ');
            if lHeader <> '' then begin
                nFileFldCount := lColIndex;
                lFound := false;
                for lFldIndex := 1 to lFieldCount do begin
                    lFieldRef := RecRef.FieldIndex(lFldIndex);
                    if HeaderMatchesField(lHeader, lFieldRef) then begin
                        anFieldNo[lColIndex] := lFieldRef.Number;
                        lFound := true;
                        break;
                    end;
                end;
                // Unknown or non-assignable (e.g. AutoIncrement) columns are ignored.
                if not lFound then
                    Error(tcMissingFieldErr, atxtFieldData[lColIndex], RecRef.Caption());
            end;
        end;
    end;

    local procedure HeaderMatchesField(pHeader: Text; pFieldRef: FieldRef): Boolean
    begin
        pHeader := UpperCase(pHeader);
        if pHeader = UpperCase(pFieldRef.Name) then
            exit(true);
        if pHeader = UpperCase(pFieldRef.Caption) then
            exit(true);
        exit(false);
    end;

    local procedure PopulateAndInsert()
    var
        lFieldRef: FieldRef;
        lColIndex: Integer;
    begin
        RecRef.Init();
        for lColIndex := 1 to nFileFldCount do
            if anFieldNo[lColIndex] <> 0 then begin
                lFieldRef := RecRef.Field(anFieldNo[lColIndex]);
                AssignField(lFieldRef, atxtFieldData[lColIndex]);
            end;
        // Imported records get an Entry No. of 'EXT' + a No. Series number,
        // overriding any value from the file, so imported data is identifiable.
        lFieldRef := RecRef.Field(1); // "Entry No."
        lFieldRef.Value := GenerateImportEntryNo();
        RecRef.Insert(true);
        nInsertedCount += 1;
    end;

    local procedure GenerateImportEntryNo(): Code[20]
    var
        lNoSeries: Codeunit "No. Series";
        lNextNo: Code[20];
    begin
        lNextNo := lNoSeries.GetNextNo(ConsSetup."IC Valuation Import Nos.", Today());
        exit(CopyStr('EXT' + lNextNo, 1, 20));
    end;

    local procedure AssignField(var pFieldRef: FieldRef; pValue: Text)
    var
        lDecimal: Decimal;
        lDate: Date;
        lBoolean: Boolean;
        lInteger: Integer;
        lBigInteger: BigInteger;
    begin
        pValue := DelChr(pValue, '<>', ' ');
        if pValue = '' then
            exit;

        case pFieldRef.Type of
            FieldType::Integer:
                if Evaluate(lInteger, pValue) then
                    pFieldRef.Value := lInteger;
            FieldType::BigInteger:
                if Evaluate(lBigInteger, pValue) then
                    pFieldRef.Value := lBigInteger;
            FieldType::Decimal:
                pFieldRef.Value := ToDecimal(pValue);
            FieldType::Date:
                pFieldRef.Value := ToDate(pValue);
            FieldType::Boolean:
                pFieldRef.Value := ToBoolean(pValue);
            else
                pFieldRef.Value := pValue;
        end;
    end;

    local procedure ClearFields()
    var
        i: Integer;
    begin
        for i := 1 to ArrayLen(atxtFieldData) do
            Clear(atxtFieldData[i]);
    end;

    local procedure IsEmptyLine(): Boolean
    var
        i: Integer;
    begin
        for i := 1 to ArrayLen(atxtFieldData) do
            if atxtFieldData[i] <> '' then
                exit(false);
        exit(true);
    end;

    local procedure ToDate(pValue: Text): Date
    var
        ResultDate: Date;
    begin
        if pValue = '' then
            exit(0D);
        // ISO 8601 first (e.g. '2026-08-26'), then session/locale format.
        if Evaluate(ResultDate, pValue, 9) then
            exit(ResultDate);
        if Evaluate(ResultDate, pValue) then
            exit(ResultDate);
        exit(0D);
    end;

    local procedure ToDecimal(pValue: Text): Decimal
    var
        ResultDecimal: Decimal;
    begin
        if pValue = '' then
            exit(0);
        if Evaluate(ResultDecimal, pValue, 9) then
            exit(ResultDecimal);
        if Evaluate(ResultDecimal, pValue) then
            exit(ResultDecimal);
        exit(0);
    end;

    local procedure ToBoolean(pValue: Text): Boolean
    var
        ResultBoolean: Boolean;
    begin
        if pValue = '' then
            exit(false);
        if Evaluate(ResultBoolean, pValue) then
            exit(ResultBoolean);
        // Accept common truthy tokens from Excel.
        case UpperCase(pValue) of
            '1', 'YES', 'Y', 'TRUE', 'X':
                exit(true);
        end;
        exit(false);
    end;
}
