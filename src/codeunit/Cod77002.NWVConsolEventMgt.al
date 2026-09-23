codeunit 77002 "NWV Consol. Event Mgt."
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Consolidate", 'OnCreateAndPostGenJnlLineOnBeforeConsolidGLAccGet', '', false, false)]
    local procedure OnCreateAndPostGenJnlLineOnBeforeConsolidGLAccGet(var GenJournalLine: Record "Gen. Journal Line"; var GLEntry: Record "G/L Entry"; var BusinessUnit: Record "Business Unit"; var TempSubsidGLAccount: Record "G/L Account")
    begin
        //Lưu lại Method theo GL Account cho từng GL Line
        //Phục vụ cho việc check lấy factor ở đâu
        GenJournalLine."NWV Consol. Trans. Method" := TempSubsidGLAccount."Consol. Translation Method";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Consolidate", 'OnBeforeTempDimSetEntryDelete', '', false, false)]
    local procedure OnBeforeTempDimSetEntryDelete(var GenJnlLine: Record "Gen. Journal Line"; var GLEntry: Record "G/L Entry")
    var
        lRec_BU: Record "Business Unit";
        ConsolidCurrExchRate: Record "Currency Exchange Rate";
        EndingDate: Date;
        Text017: Label '%1 at exchange rate %2 on %3';
        AmountToPost: Decimal;
        ConsolidAmount: Decimal;
    begin
        //Sau khi lưu lại Translation Method thì đi kiểm tra và nhân lại tỷ giá theo mong muốn
        if lRec_BU.Get(GenJnlLine."Business Unit Code") then
            if lRec_BU."Currency Code" <> '' then begin
                if lRec_BU."Data Source" = lRec_BU."Data Source"::"Local Curr. (LCY)" then
                    AmountToPost := GLEntry."Debit Amount" - GLEntry."Credit Amount"
                else
                    AmountToPost := GLEntry."Add.-Currency Debit Amount" - GLEntry."Add.-Currency Credit Amount";

                ConsolidAmount := AmountToPost * lRec_BU."Consolidation %" / 100;

                case GenJnlLine."NWV Consol. Trans. Method" of
                    GenJnlLine."NWV Consol. Trans. Method"::"Equity Rate":
                        begin
                            GenJnlLine.Amount :=
                            Round(
                              ConsolidCurrExchRate.ExchangeAmtFCYToLCY(
                                EndingDate, lRec_BU."Currency Code",
                                ConsolidAmount, lRec_BU."NWV Equity Rate"));
                            GenJnlLine.Description :=
                              CopyStr(
                                StrSubstNo(
                                  Text017,
                                  ConsolidAmount, Round(lRec_BU."NWV Equity Rate", 0.00001), EndingDate),
                                1, MaxStrLen(GenJnlLine.Description));
                        end;

                    GenJnlLine."NWV Consol. Trans. Method"::"Composite Rate":
                        begin
                            GenJnlLine.Amount :=
                          Round(
                            ConsolidCurrExchRate.ExchangeAmtFCYToLCY(
                              EndingDate, lRec_BU."Currency Code",
                              ConsolidAmount, lRec_BU."NWV Composite Rate"));
                            GenJnlLine.Description :=
                              CopyStr(
                                StrSubstNo(
                                  Text017,
                                  ConsolidAmount, Round(lRec_BU."NWV Composite Rate", 0.00001), EndingDate),
                                1, MaxStrLen(GenJnlLine.Description));
                        end;
                end;
            end;
    end;
}
