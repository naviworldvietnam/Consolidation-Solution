codeunit 77001 "NWV Cons. Rate Buffer"
{
    SingleInstance = true;

    var
        PendingBUCode: Code[20];
        PendingEquityRate, PendingCompositeRate : Decimal;
        HasEquity, HasComposite : Boolean;

    /// <summary>
    /// Clears any pending rate values and starts tracking the specified business unit.
    /// </summary>
    /// <param name="BUCode">The business unit code to track.</param>
    procedure Reset(BUCode: Code[20])
    begin
        PendingBUCode := BUCode;
        PendingEquityRate := 0;
        PendingCompositeRate := 0;
        HasEquity := false;
        HasComposite := false;
    end;

    /// <summary>
    /// Registers the equity rate to be applied on the next modify of the business unit.
    /// </summary>
    /// <param name="BUCode">The business unit code.</param>
    /// <param name="Value">The equity rate value.</param>
    procedure SetEquityRate(BUCode: Code[20]; Value: Decimal)
    begin
        PendingBUCode := BUCode;
        PendingEquityRate := Value;
        HasEquity := true;
    end;

    /// <summary>
    /// Registers the composite rate to be applied on the next modify of the business unit.
    /// </summary>
    /// <param name="BUCode">The business unit code.</param>
    /// <param name="Value">The composite rate value.</param>
    procedure SetCompositeRate(BUCode: Code[20]; Value: Decimal)
    begin
        PendingBUCode := BUCode;
        PendingCompositeRate := Value;
        HasComposite := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Business Unit", OnBeforeModifyEvent, '', false, false)]
    local procedure ApplyPendingRatesOnBusinessUnitModify(var Rec: Record "Business Unit")
    begin
        if Rec.IsTemporary() then
            exit;
        if (PendingBUCode = '') or (Rec.Code <> PendingBUCode) then
            exit;
        if HasEquity then
            Rec."NWV Equity Rate" := PendingEquityRate;
        if HasComposite then
            Rec."NWV Composite Rate" := PendingCompositeRate;
        HasEquity := false;
        HasComposite := false;
    end;
}
