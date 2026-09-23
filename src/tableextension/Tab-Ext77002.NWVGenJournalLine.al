
tableextension 77002 "NWV Gen. Journal Line" extends "Gen. Journal Line"
{
    fields
    {
        field(50100; "NWV Elimination Trans."; Boolean)
        {
            Caption = 'Elimination Transaction';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50101; "NWV EL Code"; Code[20])
        {
            Caption = 'EL Code';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50102; "NWV EL Entry No."; Integer)
        {
            Caption = 'EL Entry No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50103; "NWV EL Calc. Amount"; Decimal)
        {
            Caption = 'EL Calculated Amount';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50104; "NWV EL Calc. Amount LCY"; Decimal)
        {
            Caption = 'EL Calculated Amount (LCY)';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50105; "NWV EL Source Code"; Code[20])
        {
            Caption = 'Source Code';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50200; "NWV Consol. Trans. Method"; Option)
        {
            Caption = 'NWV Consol. Trans. Method';
            OptionCaption = 'Average Rate (Manual),Closing Rate,Historical Rate,Composite Rate,Equity Rate';
            OptionMembers = "Average Rate (Manual)","Closing Rate","Historical Rate","Composite Rate","Equity Rate";
            Editable = false;
        }
    }
    trigger OnBeforeInsert()
    begin

    end;

    trigger OnBeforeModify()
    begin
        CheckAllowModifyEliminationTrans();
    end;

    trigger OnBeforeDelete()
    begin
        CheckAllowModifyEliminationTrans();
    end;

    trigger OnAfterDelete()
    begin
        MarkEliminationEntryDeletedFromJournal();
    end;

    local procedure CheckAllowModifyEliminationTrans()
    var
        UserSetup: Record "User Setup";
    begin
        if not xRec."NWV Elimination Trans." then
            exit;

        if UserSetup.Get(UserId) then
            if UserSetup."NWV Mod Elim" then
                exit;

        Error('You are not allowed to modify or delete Elimination transactions.');
    end;

    local procedure MarkEliminationEntryDeletedFromJournal()
    var
        EliminationEntry: Record "NWV Elimination Entry";
    begin
        if not xRec."NWV Elimination Trans." then
            exit;
        if xRec."NWV EL Entry No." = 0 then
            exit;

        if not EliminationEntry.Get(xRec."NWV EL Entry No.") then
            exit;

        EliminationEntry."Deleted from Journal" := true;
        EliminationEntry."Inserted to Journal" := false;
        EliminationEntry.Modify(true);
    end;
}
