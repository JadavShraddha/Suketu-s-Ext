report 50136 "SO Link Analysis"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "SO Link Analysis Layout";

    dataset
    {
        dataitem("Sales Header"; "Sales Header")
        {
            RequestFilterFields = "No.";
            column(No_; "No.") { }
            column(Order_Date; "Order Date") { }
            column(Account_Code; "Sell-to Customer No.") { }
            column(Account_Name; "Sell-to Customer Name") { }
            column(Bill_to_Contact; "Bill-to Contact") { }
            column(Salesperson_Code; "Salesperson Code") { }
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(startDate; startDate) { }
            column(endDate; endDate) { }
            column(RowNo; RowNo) { }

            dataitem("Sales Line"; "Sales Line")
            {
                DataItemLink = "Document No." = field("No.");

                column(Item_Code_; "No.") { }
                column(Item_Name; Description) { }
                column(PO_Qty; Quantity) { }
                column(Rate_USD; "Unit Cost") { }
                column(Line_Amount; "Line Amount") { }
                column(Location_Code; "Location Code") { }
                column(LineNo; LineNo) { }
                column(Item_Reference_No_; "Item Reference No.") { }
                column(VAT__; "VAT %") { }
                column(Vat_Amt; "Amount Including VAT" - "Line Amount") { }
                column(Amount_Including_VAT; "Amount Including VAT") { }

                dataitem("Sales Shipment Line"; "Sales Shipment Line")
                {
                    DataItemLink = "Order No." = field("Document No."), "Order Line No." = field("Line No."), Type = field(Type), "No." = field("No.");
                    RequestFilterFields = "Document No.";

                    column(Receipt_No; "Document No.") { }
                    column(Receipt_Date; "Posting Date") { }
                    column(Receipt_Quantity; Quantity) { }
                    column(Line_No_; "Line No.") { }

                    dataitem("Item Ledger Entry"; "Item Ledger Entry")
                    {
                        DataItemLink = "Document No." = field("Document No."), "Item No." = field("No.");

                        column(ILE_DN_No; "Document No.") { }
                        column(SerialNo; "Serial No.") { }

                        trigger OnPreDataItem()
                        begin
                            "Item Ledger Entry".SetRange("Document Type", "Item Ledger Entry"."Document Type"::"Sales Shipment");
                            "Item Ledger Entry".SetFilter("Serial No.", '<>%1', '');
                        end;
                    }

                    trigger OnPreDataItem()
                    begin
                        "Sales Shipment Line".SetFilter(Quantity, '<>%1', 0);
                    end;
                }
                dataitem("Sales Invoice Line"; "Sales Invoice Line")
                {
                    DataItemLink = "Order No." = field("Document No."), "Order Line No." = field("Line No."), Type = field(Type), "No." = field("No.");
                    RequestFilterFields = "Document No.";

                    column(Invoice_No; "Document No.") { }
                    column(FIR_Date; "Posting Date") { }
                    column(FIR_Quantity; Quantity) { }
                    column(INV_Line_No_; "Line No.") { }

                    dataitem("Sales Cr.Memo Header"; "Sales Cr.Memo Header")
                    {
                        DataItemLink = "Applies-to Doc. No." = field("Document No.");
                        dataitem("Sales Cr.Memo Line"; "Sales Cr.Memo Line")
                        {
                            RequestFilterFields = "Document No.";
                            DataItemLink = "Document No." = field("No.");

                            column(CreditMemo_No_; "Document No.") { }
                            column(CreditMemo_Posting_Date; "Posting Date") { }
                            column(CreditMemo_Quantity; Cr_Memo_Qty) { }

                            trigger OnAfterGetRecord()
                            var
                                myInt: Integer;
                            begin
                                myInt += 1;
                                myInt := Quantity;

                                Clear(Cr_Memo_Qty);
                                Cr_Memo_Qty := "Sales Cr.Memo Line".Quantity;
                                // SalesCreditMemoLine.Reset();
                                // Clear(Qty);
                                // SalesCreditMemoLine.SetRange("Document No.", "Sales Cr.Memo Line"."Document No.");
                                // SalesCreditMemoLine.SetRange("No.", "Sales Line"."No.");
                                // SalesCreditMemoLine.SetRange(Type, SalesCreditMemoLine.Type::Item);
                                // if SalesCreditMemoLine.FindFirst() then
                                //     Qty := SalesCreditMemoLine.Quantity;
                            end;

                            trigger OnPreDataItem()
                            var
                                Desc: Text[250];
                            begin
                                // Clear(Desc);
                                // Desc := 'Invoice No. ' + "Sales Invoice Line"."Document No." + ':';
                                // "Sales Cr.Memo Line".SetFilter(Type, '=%1', "Sales Cr.Memo Line".Type::" ");
                                // "Sales Cr.Memo Line".SetFilter(Description, Desc);

                                "Sales Cr.Memo Line".SetFilter(Type, '=%1', "Sales Cr.Memo Line".Type::Item);
                                "Sales Cr.Memo Line".SetFilter("No.", "Sales Invoice Line"."No.");

                                // SalesCreditMemoLine.Reset();
                                // SalesCreditMemoLine.SetRange("Document No.", "Sales Cr.Memo Line"."Document No.");
                                // if SalesCreditMemoLine.FindFirst() then begin
                                //     Qty := SalesCreditMemoLine.Quantity;
                                // end;
                                // SalesCreditMemoLine.SetFilter(Type, '=%1', "Sales Cr.Memo Line".Type::Item);
                            end;
                        }
                    }

                    trigger OnPreDataItem()
                    begin
                        "Sales Invoice Line".SetFilter(Quantity, '<>%1', 0);
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    LineNo += 1;
                end;

                trigger OnPreDataItem()
                begin
                    LineNo := 0;
                    "Sales Line".SetRange(Type, "Sales Line".Type::Item);
                end;
            }
            trigger OnPreDataItem()
            begin
                RowNo := 0;

                "Sales Header".SetFilter("Document Type", '%1|%2', "Sales Header"."Document Type"::Order, "Sales Header"."Document Type"::Invoice);
                if (startDate <> 0D) and (EndDate <> 0D) then
                    "Sales Header".SetRange("Posting Date", startDate, EndDate)
                else
                    if startDate <> 0D then
                        "Sales Header".SetFilter("Posting Date", Format(startDate) + '..')
                    else
                        if startDate <> 0D then
                            "Sales Header".SetFilter("Posting Date", '..' + Format(EndDate));
            end;

            trigger OnAfterGetRecord()
            begin
                RowNo += 1;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                group(General)
                {
                    field(start_Date; startDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Enter the start date for the report.';
                    }
                    field(end_Date; endDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Enter the end date for the report.';
                    }
                }
            }
        }
    }

    rendering
    {
        layout("SO Link Analysis Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\SO Link Analysis.rdl';
        }
    }

    var
        LineNo: Integer;
        ReportTxt: Label 'Sales Order Link Analysis';
        RowNo: Integer;
        startDate: Date;
        endDate: Date;
        SerialNo: Code[50];
        SalesCreditMemoLine: Record "Sales Cr.Memo Line";
        Qty: Integer;
        Cr_Memo_Qty: Decimal;
}