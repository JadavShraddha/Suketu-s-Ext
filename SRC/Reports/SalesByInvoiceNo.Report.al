report 50102 SalesByInvoiceNo
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Sales By Invoice No(RDLC)";
    Caption = 'Sales By Invoice';

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName()) { }
            column(StartDate; StartDate) { }
            column(EndDate; EndDate) { }
            column(No_; "No.") { }
            column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
            column(Sell_to_Customer_Name; "Sell-to Customer Name") { }
            column(Posting_Date; "Posting Date") { }
            // column(Shipment_Date; "Shipment Date") { }
            column(Amount; Amount) { }
            column(Amount_Including_VAT; "Amount Including VAT") { }
            column(VAT; "Amount Including VAT" - Amount) { }
            column(totalQuantity; totalQuantity) { }
            column(rowNumber; rowNumber) { }
            column(netCOGS; netCOGS) { }
            column(Payment_Method_Code; "Payment Method Code") { }
            column(SalesManName; salesManName) { }
            column(SalesManCode; "Salesperson Code") { }
            dataitem("Sales Shipment Header"; "Sales Shipment Header")
            {
                // DataItemLink = "Order No." = field("Order No."), "Posting Description" = field("Posting Description");

                column(Shipment_No; "No.") { }
                column(Shipment_Date; "Shipment Date") { }
                trigger OnPreDataItem()
                begin
                    if "Sales Invoice Header"."Order No." <> '' then
                        "Sales Shipment Header".SetRange("Order No.", "Sales Invoice Header"."Order No.")
                    else
                        "Sales Shipment Header".SetRange("Posting Description", "Sales Invoice Header"."Posting Description");

                    if (DateFilter <> '..') and (DateFilter <> '') then
                        "Sales Shipment Header".SetFilter("Shipment Date", DateFilter);
                end;
            }
            trigger OnPreDataItem()
            begin
                DateFilter := '';
                rowNumber := 1;

                DateFilter := Format(StartDate) + '..' + Format(EndDate);
                if (DateFilter <> '..') And (DateFilter <> '') then
                    "Sales Invoice Header".SetFilter("Posting Date", DateFilter);
            end;

            trigger OnAfterGetRecord()
            var
                valueEntry: Record "Value Entry";
                "Salesperson/Purchaser": Record "Salesperson/Purchaser";
                SalesInvLine: Record "Sales Invoice Line";
            begin
                Clear(totalQuantity);
                Clear(netCOGS);

                rowNumber += 1;

                valueEntry.Reset();
                valueEntry.SetRange("Document No.", "Sales Invoice Header"."No.");
                valueEntry.SetRange("Document Type", valueEntry."Document Type"::"Sales Invoice");
                valueEntry.SetRange("Item Ledger Entry Type", valueEntry."Item Ledger Entry Type"::Sale);

                if valueEntry.FindSet() then
                    repeat
                        netCOGS += valueEntry."Cost Amount (Actual)";
                    until valueEntry.Next() = 0;

                "Salesperson/Purchaser".Reset();
                "Salesperson/Purchaser".SetFilter(Code, "Sales Invoice Header"."Salesperson Code");
                if "Salesperson/Purchaser".FindFirst() then
                    salesManName := "Salesperson/Purchaser".Name;

                // Calc Total Qty
                Clear(SalesInvLine);
                Clear(totalQuantity);
                SalesInvLine.SetRange("Document No.", "Sales Invoice Header"."No.");
                if SalesInvLine.FindSet() then
                    repeat
                        totalQuantity += SalesInvLine.Quantity;
                    until SalesInvLine.Next() = 0;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group("Period Filter")
                {
                    field(Start_Date; StartDate)
                    {
                        Caption = 'Start Date';
                        Visible = true;
                        ToolTip = 'Specifies the date from which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                    field(End_Date; EndDate)
                    {
                        Caption = 'End Date';
                        Visible = true;
                        ToolTip = 'Specifies the End date till  which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Sales By Invoice No(RDLC)")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\salesByInvoiceNo.rdl';
            Caption = 'Sales By Invoice No';
        }
    }

    var
        StartDate: Date;
        EndDate: Date;
        totalQuantity: Integer;
        rowNumber: Integer;
        netCOGS: Decimal;
        salesManName: Text[100];
        DateFilter: Text;
}