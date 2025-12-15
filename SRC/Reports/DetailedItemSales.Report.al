report 50104 "Detailed Item Sales"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Detailed Item Sales Report( RDLC)";
    Caption = 'Detailed Item Sales';

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName()) { }
            column(Posting_Date; "Posting Date") { }
            column(SDate; StartDate) { }
            column(EDate; EndDate) { }
            column(month; DATE2DMY("Posting Date", 2)) { }
            column(InvoiceNo; "No.") { }
            column(Created_User_; UserId) { }
            column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
            column(customerName; "Sell-to Customer Name") { }
            column(salespersonName; salespersonName) { }
            column(SalesPersonCode; "Salesperson Code") { }
            column(Location_Code; "Location Code") { }
            column(location; location) { }
            column(SO; "Order No.") { }
            column(CustomerPO; "External Document No.") { }
            column(PaymentMethod; "Payment Method Code") { }
            column(ContactPerson; ContactPerson) { }
            dataitem("Sales Invoice Line"; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");
                column(InvoicedQty; Quantity) { }
                column(itemCode; "No.") { }
                column(Item_Category_Code; "Item Category Code") { }
                column(Description; Item_Dec) { }
                column(Unit_of_Measure; "Unit of Measure") { }
                column(Line_Discount__; "Line Discount %") { }
                column(Line_Discount_Amount; "Line Discount Amount") { }
                column(Unit_Cost; UnitCost) { }
                column(netSales; "Line Amount") { }
                column(tax; "Amount Including VAT" - "Line Amount") { }
                column(InvoiceAmount; "Amount Including VAT") { }
                column(netCOGS; netCOGS) { }
                column(rowNumber; rowNumber) { }
                // column(customerName; customerName) { }
                // column(salespersonName; salespersonName) { }
                // column(SalesPersonCode; SalesPersonCode) { }
                // column(Location_Code; "Location Code") { }
                // column(location; location) { }
                // column(SO; SO) { }
                // column(CustomerPO; CustomerPO) { }
                column(Item_Reference_No_; Item_Reference_No_) { }
                column(Line_No_; "Line No." / 10000) { }
                // column(PaymentMethod; PaymentMethod) { }
                // column(ContactPerson; ContactPerson) { }

                dataitem("Sales Shipment Header"; "Sales Shipment Header")
                {
                    column(Shipment_No_; "No.") { }

                    dataitem("Item Ledger Entry"; "Item Ledger Entry")
                    {
                        DataItemLink = "Document No." = field("No.");

                        column(ILE_DN_No; "Document No.") { }
                        column(Serial_No_; "Serial No.") { }

                        trigger OnPreDataItem()
                        begin
                            "Item Ledger Entry".SetRange("Document Type", "Item Ledger Entry"."Document Type"::"Sales Shipment");
                            "Item Ledger Entry".SetFilter("Serial No.", '<>%1', '');
                        end;
                    }
                    trigger OnPreDataItem()
                    var
                        SalesInvHdr: Record "Sales Invoice Header";
                    begin
                        if "Sales Invoice Header"."Order No." <> '' then
                            "Sales Shipment Header".SetRange("Order No.", "Sales Invoice Header"."Order No.")
                        else
                            "Sales Shipment Header".SetRange("Posting Description", "Sales Invoice Header"."Posting Description")
                    end;
                }

                trigger OnPreDataItem()
                begin
                    rowNumber := 0;
                    "Sales Invoice Line".SetFilter(Type, Format("Sales Invoice Line".Type::Item));
                end;

                trigger OnAfterGetRecord()
                var
                    customer: Record Customer;
                    salesInvoiceHeader: Record "Sales Invoice Header";
                    SalesPerson: Record "Salesperson/Purchaser";
                    valueEntry: Record "Value Entry";
                    Item: Record Item;
                begin
                    rowNumber += 1;
                    customer.Reset();
                    if customer.get("Sell-to Customer No.") then
                        customerName := customer.Name;

                    salesInvoiceHeader.Reset();
                    if salesInvoiceHeader.get("Document No.") then begin
                        SO := salesInvoiceHeader."Order No.";
                        CustomerPO := salesInvoiceHeader."External Document No.";
                        ContactPerson := salesInvoiceHeader."Bill-to Contact";
                        PaymentMethod := salesInvoiceHeader."Payment Method Code";

                        SalesPersonCode := salesInvoiceHeader."Salesperson Code";
                        SalesPerson.Reset();
                        if SalesPerson.Get(salesInvoiceHeader."Salesperson Code") then
                            salespersonName := SalesPerson.Name;
                    end;


                    Clear(netCOGS);
                    valueEntry.Reset();
                    valueEntry.SetFilter("Document No.", "Document No.");
                    valueEntry.SetFilter("Item Ledger Entry Type", '%1', valueEntry."Item Ledger Entry Type"::Sale);
                    valueEntry.SetFilter("Document Type", '%1', valueEntry."Document Type"::"Sales Invoice");
                    valueEntry.SetFilter("Item No.", "No.");
                    if valueEntry.FindSet() then
                        repeat
                            netCOGS += valueEntry."Cost Amount (Actual)";
                        until valueEntry.Next() = 0;

                    Clear(Item_Reference_No_);
                    if Item.Get("Sales Invoice Line"."No.") then begin
                        Item_Dec := Item.Description;
                        Item_Reference_No_ := Item."Item Reference Number";
                        UnitCost := Item."Unit Cost";
                    end;
                end;
            }
            trigger OnPreDataItem()
            var
                myInt: Integer;
            begin
                // rowNumber := 0;

                if (StartDate <> 0D) and (EndDate <> 0D) then
                    "Sales Invoice Line".SetRange("Posting Date", StartDate, EndDate)
                else
                    if StartDate <> 0D then
                        "Sales Invoice Line".SetFilter("Posting Date", Format(StartDate) + '..')
                    else
                        if EndDate <> 0D then
                            "Sales Invoice Line".SetFilter("Posting Date", '..' + Format(EndDate));

                if itemFilter <> '' then
                    "Sales Invoice Line".SetFilter("No.", '%1', itemFilter);
            end;


            trigger OnAfterGetRecord()
            var
                myInt: Integer;
            begin
                // rowNumber += 1;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group("Item Filter")
                {
                    field(ItemFil; itemFilter)
                    {
                        Caption = 'Item';
                        ToolTip = 'Item';
                        ApplicationArea = all;
                        Visible = true;
                        TableRelation = Item;
                    }
                }
                group("Period Filter")
                {
                    field(SDate; StartDate)
                    {
                        Caption = 'Start Date';
                        Visible = true;
                        ToolTip = 'Specifies the date from which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                    field(EDate; EndDate)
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
        layout("Detailed Item Sales Report( RDLC)")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Detailed Item Sales Report.rdl';
            Caption = 'Detailed Item Sales Report';
        }
    }

    var
        StartDate: Date;
        netCOGS: Decimal;
        EndDate: Date;
        rowNumber: Integer;
        ContactPerson: Text[100];
        PaymentMethod: Code[30];
        customerName: Text[100];
        salespersonName: Text[100];
        SalesPersonCode: Text[50];
        location: Text[100];
        itemFilter: Code[200];
        SO: Code[20];
        CustomerPO: Code[35];
        Item_Reference_No_: Code[35];
        Item_Dec: Text[100];
        UnitCost: Decimal;
}