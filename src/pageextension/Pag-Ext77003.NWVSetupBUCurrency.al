pageextension 77003 "NWV Setup BU Currency" extends "Setup Business Unit Currency"
{
    layout
    {
        addbefore(Adjustment)
        {
            field(EnquityRate; Rec."NWV Equity Rate")
            {
                ApplicationArea = Basic, Suite;

                ToolTip = 'Specifies the equity exchange rate to use for the business unit.';
                DecimalPlaces = 0 : 15;

                trigger OnValidate()
                begin
                    RateBuffer.SetEquityRate(Rec.Code, Rec."NWV Equity Rate");
                end;

                trigger OnDrillDown()
                var
                    NewFactor: Decimal;
                begin
                    NewFactor := Rec."NWV Equity Rate";
                    if ShowCurrencySelector(NewFactor) then begin
                        Rec."NWV Equity Rate" := NewFactor;
                        RateBuffer.SetEquityRate(Rec.Code, NewFactor);
                        CurrPage.Update(false);
                    end;
                end;
            }
            field(CompositeRate; Rec."NWV Composite Rate")
            {
                ApplicationArea = Basic, Suite;

                ToolTip = 'Specifies the composite exchange rate to use for the business unit.';
                DecimalPlaces = 0 : 15;

                trigger OnValidate()
                begin
                    RateBuffer.SetCompositeRate(Rec.Code, Rec."NWV Composite Rate");
                end;

                trigger OnDrillDown()
                var
                    NewFactor: Decimal;
                begin
                    NewFactor := Rec."NWV Composite Rate";
                    if ShowCurrencySelector(NewFactor) then begin
                        Rec."NWV Composite Rate" := NewFactor;
                        RateBuffer.SetCompositeRate(Rec.Code, NewFactor);
                        CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        // Start tracking this business unit. Pending rate values entered on this temporary
        // page are applied to the real record when the base flow modifies the Business Unit
        // (see codeunit "NWV Cons. Rate Buffer"). This avoids modifying the record while the
        // caller still holds it, which would raise a "record is not up-to-date" error.
        RateBuffer.Reset(Rec.Code);
    end;

    local procedure ShowCurrencySelector(var Factor: Decimal) ValueChanged: Boolean
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        CurrencyFactorSelector: Page "NWV Currency Factor Selector";
        NewFactor: Decimal;
    begin
        GeneralLedgerSetup.Get();
        CurrencyFactorSelector.SetBusinessUnit(Rec);
        CurrencyFactorSelector.SetConsolidationCurrencyCode(GeneralLedgerSetup."LCY Code");
        CurrencyFactorSelector.SetBusinessUnitCurrencyCode(Rec."Currency Code");
        CurrencyFactorSelector.SetCurrencyFactor(Factor);
        if CurrencyFactorSelector.RunModal() <> Action::OK then
            exit(false);
        NewFactor := CurrencyFactorSelector.GetCurrencyFactor();
        ValueChanged := NewFactor <> Factor;
        Factor := NewFactor;
    end;

    var
        RateBuffer: Codeunit "NWV Cons. Rate Buffer";
}
