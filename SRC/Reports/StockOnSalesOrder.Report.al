report 50110 "Stock On Sales Order"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Stock On Sales Order Layout";

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";

            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(No_; "No.") { }
            column(Item_Name; Description) { }
            column(Item_Reference_Number; "Item Reference Number") { }
            column(Inventory; Inventory) { }
            column(Inventory_Value; Inventory_Value) { }
            column(On_Order; "Qty. on Sales Order") { }
            column(On_Order_Value; On_Order_Value) { }
            column(Sales_Qty_6_Months; Sales_Qty_6_Months) { }
            column(Sales_Qty_1_Year; Sales_Qty_1_Year) { }
            column(RowNo; RowNo) { }

            trigger OnAfterGetRecord()
            var
                PostedSalesInvLines: Record "Sales Invoice Line";
            begin
                RowNo += 1;
                Inventory_Value := Inventory * "Unit Cost";
                On_Order_Value := "Qty. on Sales Order" * "Unit Cost";

                PostedSalesInvLines.SetFilter("No.", "No.");
                PostedSalesInvLines.SetRange("Posting Date", CalcDate('<-6M>', WorkDate()), WorkDate());

                Sales_Qty_6_Months := 0;
                if PostedSalesInvLines.FindSet() then
                    repeat
                        Sales_Qty_6_Months += PostedSalesInvLines.Quantity;
                    until PostedSalesInvLines.Next() = 0;

                PostedSalesInvLines.SetRange("Posting Date", CalcDate('<-1Y>', WorkDate()), CalcDate('<-6M>', WorkDate()));
                Sales_Qty_1_Year := 0;
                If PostedSalesInvLines.FindSet() then
                    repeat
                        Sales_Qty_1_Year += PostedSalesInvLines.Quantity;
                    until PostedSalesInvLines.Next() = 0;
                Sales_Qty_1_Year := Sales_Qty_6_Months + Sales_Qty_1_Year;
            end;

            trigger OnPreDataItem()
            begin
                RowNo := 0;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    rendering
    {
        layout("Stock On Sales Order Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock-On Sales-Order(RDLC).rdl';
        }
    }

    var
        Inventory_Value: Decimal;
        On_Order_Value: Decimal;
        Sales_Qty_6_Months: Decimal;
        Sales_Qty_1_Year: Decimal;
        RowNo: Integer;
        ReportTxt: Label 'Stock On Sales Order';
}