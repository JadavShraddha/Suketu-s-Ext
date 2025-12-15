report 50100 "Open Sales Order Report"
{
    Caption = 'Open Sales Order Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Open Sales Order";

    dataset
    {
        dataitem(SalesHeader; "Sales Header")
        {
            DataItemTableView =WHERE("Document Type" = CONST(Order));
            RequestFilterFields = "No.", "Sell-to Customer No.", "Order Date";
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName()) { }
            // column(StartDate; StartDate) { }
            // column(EndDate; EndDate) { }
            column(Order_No; "No.")
            {
                Caption = 'Order No.';
            }
            column(Status;Status){}
            column(RowNo;RowNo){}

            column(Sell_to_Customer_No_;"Sell-to Customer No.")
            {
                Caption = 'Customer No.';
            }

            column(Sell_to_Customer_Name;"Sell-to Customer Name")
            {
                Caption = 'Customer Name';
            }

            column(Order_Date; "Order Date")

            {

                Caption = 'Order Date';

            }

            dataitem(SalesLine; "Sales Line")
            {
                DataItemLink = "Document No." = FIELD("No.");
                DataItemTableView = WHERE("Document Type" = CONST(Order), "Outstanding Quantity" = FILTER(> 0));

                column(Document_Type; "Document Type")
                {
                    Caption = 'Type';
                }

                column(Item_No; "No.")
                {
                    Caption = 'Item No.';
                }

                column("Description"; Description)

                {
                    Caption = 'Description';

                }

                column("Quantity"; Quantity)

                {

                    Caption = 'Quantity';

                }

                column(Outstanding_Quantity; "Outstanding Quantity")

                {

                    Caption = 'Outstanding Qty';

                }

                column(Unit_Price_excl_VAT; "Unit Price")

                {

                    Caption = 'Unit Price (Excl. VAT)';

                }

                column(Line_Amount_Discount; "Line Discount Amount")

                {

                    Caption = 'Line Amount Discount';

                }

                column(Inv_Discount_Amount_excl_VAT; "Inv. Discount Amount")

                {

                    Caption = 'Invoice Discount (Excl. VAT)';

                }

                column(Outstanding_Order; "Outstanding Amount")

                {

                    Caption = 'Outstanding Order Value';

                }

                // Optional calculated field (if you want to show back order qty)

                column(Quantity_on_Back_Order; qtyonbackorder)
                {
                    Caption = 'Qty on Back Order';

                }
                trigger OnAfterGetRecord()
                var
                    myInt: Integer;
                    // purchaseLine: Record "Purchase Line";
                    Item: Record item;
                begin
                    RowNo += 1;

                    if item.Get(SalesLine."No.") then
                        qtyonbackorder := Item.Inventory - SalesLine.Quantity - SalesLine."Quantity Shipped";
                    
                    if qtyonbackorder < 0 then
                        qtyonbackorder := qtyonbackorder * -1
                    else
                        qtyonbackorder := 0;

                    // purchaseLine.SetRange("Document Type", purchaseLine."Document Type"::Order);
                    // purchaseLine.SetRange(Type, purchaseLine.Type::Item);
                    // purchaseLine.SetFilter("No.", SalesLine."No.");
                    //     qtyonbackorder := 0;
                    // if purchaseLine.FindSet() then begin
                    //     repeat
                    //         qtyonbackorder += purchaseLine."Quantity Received";
                    //     until purchaseLine.Next() = 0;
                    // end;
                end;

                trigger OnPreDataItem()
                begin
                    SalesLine.SetRange(Type, SalesLine.Type::Item);
                end;

            }
            trigger OnPreDataItem()
            var
                myInt: Integer;
                SalesLine: Record "Sales Line";
            begin
                RowNo := 0;

                SalesLine.SetRange(Type, SalesLine.Type::Item);
                SalesLine.SetRange("Document Type", SalesHeader."Document Type"::Order);
                SalesLine.SetFilter("Document No.", SalesHeader."No.");
                if SalesLine.IsEmpty() then
                    RowNo+=1;
            end;
        }

    }

    requestpage

    {

        layout

        {

            area(content)

            {

                group(Group)

                {

                    field("Filter by Customer"; SalesHeader."Sell-to Customer No.")

                    {

                        ApplicationArea = All;

                    }

                    field("Filter by Order Date"; SalesHeader."Order Date")

                    {

                        ApplicationArea = All;

                    }

                }

            }
        }
        actions
        {
        }
    }

    rendering
    {
        layout("Open Sales Order")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Open Sales Order.rdl';
        }
    }
    labels
    {
        ReportTitle = 'Open Sales Order Report';

    }

    var
        RowNo: Integer;
        qtyonbackorder: Integer;
}

