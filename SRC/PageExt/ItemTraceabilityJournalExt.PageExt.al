pageextension 50303 "Item Traceability Journal Ext" extends "Item Traceability Journal"
{
    actions
    {
        addafter(Post)
        {
            action(GetAdjustmentData)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Get Adjustment Inventory';
                Image = CalculateWarehouseAdjustment;
                ToolTip = 'Suggest inventory adjustments for items based on their serial number and location';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    InventoryMatch: Report "Inventory Match Report";
                    PhyInvAdjustment: Codeunit "Phy. Inv. Adjustment";
                begin
                    InventoryMatch.Run();
                end;
            }
            action(Print)
            {
                ApplicationArea = All;
                Caption = 'Print';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = report "Physical Count Journal Report";
            }
        }
        // addafter(DeleteAll)
        // {

        //     group(Reporting)
        //     {
        //         action(GetAdjustmentData)
        //         {
        //             ApplicationArea = Basic, Suite;
        //             Caption = 'Get Adjustment Inventory';
        //             Image = CalculateWarehouseAdjustment;
        //             ToolTip = 'Suggest inventory adjustments for items based on their serial number and location';
        //             // Promoted = true;
        //             // PromotedCategory = Report;

        //             trigger OnAction()
        //             var
        //                 InventoryMatch: Report "Inventory Match Report";
        //                 PhyInvAdjustment: Codeunit "Phy. Inv. Adjustment";
        //             begin
        //                 InventoryMatch.Run();
        //             end;
        //         }
        //         action(Print)
        //         {
        //             ApplicationArea = All;
        //             Caption = 'Print';
        //             Image = Print;
        //             // Promoted = true;
        //             // PromotedCategory = Report;
        //             RunObject = report "Physical Count Journal Report";
        //         }
        //     }
        // }
    }

    var
    // sad: Page 9022
}