page 77013 "NWV Currency Factor Selector"
{
    PageType = StandardDialog;
    Caption = 'Currency Factor Selector';
    SourceTable = Integer;
    SourceTableTemporary = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            field(BusinessUnitCurrency; BusinessUnitCurrencyCode)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Business Unit Currency';
                Editable = false;
                Visible = false;
                ToolTip = 'Specifies the currency code of the business unit.';
            }
            field(ConsolidationCurrency; ConsolidationCurrencyCode)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Consolidation Currency';
                Editable = false;
                Visible = false;
                ToolTip = 'Specifies the currency code of the consolidation company.';
            }
            field(ExchangeRateAmount; ExchangeRateAmount)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Exchange Rate Amount';
                DecimalPlaces = 0 : 15;
                ToolTip = 'Specifies the exchange rate amount that is the basis for the currency factor.';

            }
            field(RelationalExchangeRateAmount; RelationalExchRateAmount)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Relational Exch. Rate Amount';
                DecimalPlaces = 0 : 15;
                ToolTip = 'Specifies the relational exchange rate amount that is used to calculate the currency factor.';

            }
            field(CurrencyFactor; CurrencyFactor)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Currency Factor';
                Editable = false;
                Visible = false;
                DecimalPlaces = 0 : 15;
                ToolTip = 'Specifies the resulting currency factor. G/L Entries from the business unit will be divided by this factor.';
            }
        }
    }

    var
        BusinessUnitCode: Code[20];
        RateType: Enum "NWV Cons. Rate Type";
        BusinessUnitCurrencyCode, ConsolidationCurrencyCode : Code[10];
        ExchangeRateAmount, RelationalExchRateAmount, CurrencyFactor : Decimal;
        ValueCantBeZeroErr: Label 'Please enter a value different from zero.';

        SpecifiedAmountNonZeroErr: Label 'The exchange rate amount must be different than zero.';

    procedure SetBusinessUnitCurrencyCode(CurrencyCode: Code[10])
    begin
        BusinessUnitCurrencyCode := CurrencyCode;
    end;

    procedure SetBusinessUnit(var pBusinessUnit: Record "Business Unit")
    begin
        BusinessUnitCode := pBusinessUnit.Code;
    end;

    procedure SetConsolidationCurrencyCode(CurrencyCode: Code[10])
    begin
        ConsolidationCurrencyCode := CurrencyCode;
    end;

    procedure SetCurrencyFactor(Factor: Decimal)
    begin
        if Factor <> 0 then begin
            ExchangeRateAmount := 100 / Factor;
            RelationalExchRateAmount := 100;
        end;

    end;

    procedure GetCurrencyFactor(): Decimal
    begin
        exit(RelationalExchRateAmount / ExchangeRateAmount);
    end;
}
