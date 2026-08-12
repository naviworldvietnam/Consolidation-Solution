pageextension 50100 "NWV General Journal" extends "General Journal"
{
    actions
    {
        addlast("F&unctions")
        {
            action("Import from Excel")
            {
                ApplicationArea = Suite;
                Caption = 'Import from Excel';
                Ellipsis = true;
                Image = ImportExcel;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Import General Journal Line.';

                trigger OnAction()
                var
                    lConfirm: Label 'Do you want to import General Journal Line?';
                begin
                    if not Confirm(lConfirm, false) then
                        exit;

                    if gCU_NWVOPManagement.ImportGenJournalLine(Rec."Journal Template Name", Rec."Journal Batch Name") then
                        Message(lSuccess);
                end;
            }
        }
    }
    var
        gCU_NWVOPManagement: Codeunit "NWV OP Mngt.";
        lSuccess: Label 'Success!';
}
