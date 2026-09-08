codeunit 77000 "NWV OP Mngt."
{
    trigger OnRun()

    begin
    end;


    /// <summary> 
    /// Description for ImportGenJournalLine.
    /// </summary>
    procedure ImportGenJournalLine(JTemplateName: Code[10]; JBatchName: Code[10]): Boolean
    var
        lXmlport_ImportGenJournalLine: XmlPort "NWV Import Gen Journal Line";
        lOutStr: OutStream;
        lConvertStreamErr: Label 'Convert Excel to OutStream error.';
        lRec_ExcelBuff: Record "XML Buffer" temporary;
        lInStream: InStream;
        lToFile: Text;
    begin
        lRec_ExcelBuff."Value BLOB".CreateOutStream(lOutStr, TextEncoding::UTF8);

        if not ConvertExcel2OutStreamUnicode(lOutStr) then
            exit;

        lRec_ExcelBuff."Value BLOB".CreateInStream(lInStream, TextEncoding::UTF8);

        lXmlport_ImportGenJournalLine.setFilter(JTemplateName, JBatchName);
        lXmlport_ImportGenJournalLine.SetSource(lInStream);
        lXmlport_ImportGenJournalLine.Import();

        exit(true);
    end;

    /// <summary> 
    /// Description for ImportGenJournalLine.
    /// </summary>


    #region excel

    procedure GetMaxRowFrmExcel(var pRec_ExcelBuff: Record "Excel Buffer" temporary) ReturnInt: Integer
    var
        lNotTemporary: Label 'Data must be temporary.';
    begin
        if not pRec_ExcelBuff.IsTemporary then Error(lNotTemporary);
        pRec_ExcelBuff.Reset();
        ReturnInt := 0;
        if pRec_ExcelBuff.FindLast() then ReturnInt := pRec_ExcelBuff."Row No.";
    end;

    procedure GetExcelValueAsText(var pRec_ExcelBuff: Record "Excel Buffer" temporary; pRow: Integer; pCol: Integer) ReturnTxt: Text
    begin
        pRec_ExcelBuff.Reset();
        if pRec_ExcelBuff.get(pRow, pCol) then
            ReturnTxt := pRec_ExcelBuff."Cell Value as Text";
    end;

    procedure InitExcelBuff(var pRec_ExcelBuff: Record "Excel Buffer" temporary): Boolean
    var
        lConvertStreamErr: Label 'Convert Excel to OutStream error.';
        lInStream: InStream;
        lFileFilter: Text;
        lSheetName: Text[250];
        lErrorTxt: Text;
        lFileName: Text;
        lErrorSheetNameBlank: Label 'Sheetname must be not blank.';
        lErrorColumnZero: Label 'Total column must be not Zero.';
        lFileInStr: InStream;
        lInvalidFileFormat: Label 'Only Excel files in .xlsx format are allowed.';
    begin
        lFileFilter := 'Excel Files (*.xlsx)|*.xlsx';
        Clear(lFileInStr);
        if not UploadIntoStream('Upload file', 'C:\', lFileFilter, lFileName, lFileInStr) then
            exit;
        if not LowerCase(lFileName).EndsWith('.xlsx') then
            Error(lInvalidFileFormat);
        lSheetName := pRec_ExcelBuff.SelectSheetsNameStream(lFileInStr);
        if lSheetName = '' then
            Error(lErrorSheetNameBlank);
        lErrorTxt := pRec_ExcelBuff.OpenBookStream(lFileInStr, lSheetName);
        if lErrorTxt <> '' then
            Error(lErrorTxt);
        pRec_ExcelBuff.ReadSheet();

        exit(true);
    end;


    /// <summary> 
    /// Description for ConvertExcel2InStreamUnicode.
    /// </summary>
    /// <param name="pOutStr">Parameter of type OutStream.</param>
    procedure ConvertExcel2OutStreamUnicode(var pOutStr: OutStream) ReturnBool: Boolean
    var
        lRec_ExcelBuff: Record "Excel Buffer" temporary;
        lLineStr: Text;
        lMaxRow: Integer;
        lMaxCol: Integer;
        lCurrRow: Integer;
        lChar13: Char;
        lChar10: Char;
    begin
        if not InitExcelBuff(lRec_ExcelBuff) then
            exit;

        lMaxCol := GetTotalCol(lRec_ExcelBuff);
        lMaxRow := GetTotalRow(lRec_ExcelBuff);

        lChar13 := 13;
        lChar10 := 10;
        for lCurrRow := 1 to lMaxRow do begin
            lLineStr := '';
            ConvertExcelBuffer2UnicodeTextByRow(lRec_ExcelBuff, lCurrRow, lMaxCol, lLineStr);
            pOutStr.WriteText(lLineStr + Format(lChar13) + Format(lChar10));
        end;

        exit(true);
    end;

    /// <summary> 
    /// Get Fields Name
    /// </summary>
    /// <param name="pRec_ExcelBuff">Parameter of type Record "Excel Buffer" temporary.</param>
    /// <returns>Return variable "Integer".</returns>
    local procedure GetTotalCol(var pRec_ExcelBuff: Record "Excel Buffer" temporary) ReturnInt: Integer
    begin
        Clear(pRec_ExcelBuff);
        pRec_ExcelBuff.SetRange("Row No.", 1);
        pRec_ExcelBuff.FindLast();
        ReturnInt := pRec_ExcelBuff."Column No.";
    end;

    /// <summary> 
    /// Description for GetTotalRow.
    /// </summary>
    /// <param name="pRec_ExcelBuff">Parameter of type Record "Excel Buffer" temporary.</param>
    /// <returns>Return variable "Integer".</returns>
    local procedure GetTotalRow(var pRec_ExcelBuff: Record "Excel Buffer" temporary) ReturnInt: Integer
    begin
        Clear(pRec_ExcelBuff);
        pRec_ExcelBuff.FindLast();
        ReturnInt := pRec_ExcelBuff."Row No.";
    end;


    /// <summary> 
    /// Description for GetSeparator.
    /// </summary>
    local procedure GetSeparator() ReturnTxt: Text
    var
        lCharTab: Char;
    begin
        lCharTab := 9;
        ReturnTxt := Format(lCharTab);
    end;

    /// <summary> 
    /// Description for ConvertExcelBuffer2UnicodeTextByRow.
    /// </summary>
    /// <param name="pRec_ExcelBuff">Parameter of type Record "Excel Buffer" temporary.</param>
    /// <param name="pRowNo">Parameter of type Integer.</param>
    /// <param name="pMaxCol">Parameter of type Integer.</param>
    /// <param name="pLineContent">Parameter of type Text.</param>
    /// <returns>Return variable "Boolean".</returns>
    local procedure ConvertExcelBuffer2UnicodeTextByRow(var pRec_ExcelBuff: Record "Excel Buffer" temporary; pRowNo: Integer; pMaxCol: Integer; var pLineContent: Text): Boolean
    var
        lCurrCol: Integer;
        lFieldValue: Text;
    begin
        pLineContent := '';

        for lCurrCol := 1 to pMaxCol do begin
            lFieldValue := '';
            if pRec_ExcelBuff.get(pRowNo, lCurrCol) then
                lFieldValue := pRec_ExcelBuff."Cell Value as Text";
            if lCurrCol > 1 then begin
                pLineContent := pLineContent + GetSeparator + lFieldValue;
            end else
                pLineContent := lFieldValue;
        end;
    end;

    #endregion excel



}