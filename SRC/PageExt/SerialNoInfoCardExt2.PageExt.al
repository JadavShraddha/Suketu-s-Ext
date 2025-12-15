pageextension 50302 "Serial No Info Card Ext 2" extends "Serial No. Information Card"
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addafter(PrintLabel)
        {
            action(PrintCustomisedLable)
            {
                ApplicationArea = All;
                Image = Print;
                Caption = 'Print Label Customised';
                ToolTip = 'Print Label';
                Promoted = true;
                PromotedCategory = Report;
                trigger OnAction()
                var
                    sourceId: Code[20];
                    reservEntry: Record "Reservation Entry";
                    itemTracking: Page "Item Tracking Lines";
                begin
                    reservEntry.Reset();
                    reservEntry.SetFilter("Serial No.", Rec."Serial No.");
                    if reservEntry.FindFirst()
                    then begin
                        sourceId := reservEntry."Source ID";
                    end;
                    reservEntry.Reset();
                    reservEntry.SetFilter("Source ID", sourceId);
                    reservEntry.SetFilter("Item No.", Rec."Item No.");
                    Report.Run(Report::"SN Label Customized", true, true, reservEntry);
                end;
            }
        }
    }

    var
        salesSubform: Page "Sales Order Subform";
        reseEntry: Record "Reservation Entry";
        salesStatistics: Page "Sales Invoice Statistics";
        customer: Page "Customer Card";
        custRecord: Record Customer;
}