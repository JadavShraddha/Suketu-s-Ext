report 50120 "PO Link Analysis"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "PO Link Analysis.rdl";

    dataset
    {
        dataitem("Purchase Header"; "Purchase Header")
        {
            RequestFilterFields = "No.", Status;
            column(No_; "No.") { }
            column(Order_Date; "Order Date") { }
            column(Account_Code; "Buy-from Vendor No.") { }
            column(Account_Name; "Buy-from Vendor Name") { }
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(startDate; startDate) { }
            column(endDate; endDate) { }
            column(RowNo; RowNo) { }
            column(BAYAN; "BAYAN No.") { }
            column(VendorNo; VendorNo) { }

            dataitem("Purchase Line"; "Purchase Line")
            {
                DataItemLink = "Document No." = field("No.");

                column(Item_Code_; "No.") { }
                column(Item_Name; Description) { }
                column(PO_Qty; Quantity) { }
                column(Rate_USD; "Unit Cost") { }
                column(Line_Amount; "Line Amount") { }
                column(Location_Code; "Location Code") { }
                column(PO_Line_No_; "Line No." / 10000) { }
                column(LineNo; LineNo) { }
                column(Item_Reference_No_; "Item Reference No.") { }
                column(Still_To_Inv_Qty; Quantity - "Quantity Invoiced") { }
                column(Still_To_Inv_Value; (Quantity - "Quantity Invoiced") * "Unit Cost") { }
                column(Still_To_GR_Qty; Quantity - "Quantity Received") { }
                column(Still_To_GR_Value; (Quantity - "Quantity Received") * "Unit Cost") { }

                dataitem(Posted_Doc_Loop; Integer)
                {
                    column(Posted_Doc_Number; Number) { }
                    column(RcptAndInvQty; RcptAndInvQty.Get(Posted_Doc_Loop.Number)) { }
                    column(DocNo; DocNo.Get(Posted_Doc_Loop.Number)) { }
                    column(DocDate; DocDate.Get(Posted_Doc_Loop.Number)) { }
                    column(DocType; DocType.Get(Posted_Doc_Loop.Number)) { }

                    trigger OnAfterGetRecord()
                    begin
                        // No specific action needed here for now
                        if RcptAndInvQty.Count = 0 then
                            CurrReport.SKIP();
                    end;

                    trigger OnPreDataItem()
                    var
                        TotalDoc: Integer;
                    Begin
                        TotalDoc := InsertPostedDoc();
                        if TotalDoc = 0 then
                            CurrReport.SKIP()
                        else
                            Posted_Doc_Loop.SetRange(Number, 1, TotalDoc);
                    end;
                }

                // dataitem("Purch. Rcpt. Line"; "Purch. Rcpt. Line")
                // {
                //     DataItemLink = "Order No." = field("Document No."), "Order Line No." = field("Line No."), Type = field(Type), "No." = field("No.");
                //     RequestFilterFields = "Document No.";

                //     column(Receipt_No; "Document No.") { }
                //     column(Receipt_Date; "Posting Date") { }
                //     column(Receipt_Quantity; Quantity) { }
                //     column(Line_No_; "Line No.") { }

                //     trigger OnPreDataItem()
                //     begin
                //         "Purch. Rcpt. Line".SetFilter(Quantity, '<>%1', 0);

                //         if (startDate <> 0D) and (EndDate <> 0D) then
                //             "Purch. Rcpt. Line".SetRange("Posting Date", startDate, EndDate)
                //         else
                //             if startDate <> 0D then
                //                 "Purch. Rcpt. Line".SetFilter("Posting Date", Format(startDate) + '..')
                //             else
                //                 if startDate <> 0D then
                //                     "Purch. Rcpt. Line".SetFilter("Posting Date", '..' + Format(EndDate));
                //     end;
                // }
                // dataitem("Purch. Inv. Line"; "Purch. Inv. Line")
                // {
                //     DataItemLink = "Order No." = field("Document No."), "Order Line No." = field("Line No."), Type = field(ype), "No." = field("No.");
                //     RequestFilterFields = "Document No.";

                //     column(Invoice_No; "Document No.") { }
                //     column(FIR_Date; "Posting Date") { }
                //     column(FIR_Quantity; Quantity) { }
                //     column(INV_Line_No_; "Line No.") { }

                //     trigger OnPreDataItem()
                //     begin
                //         "Purch. Inv. Line".SetFilter(Quantity, '<>%1', 0);
                //         if (startDate <> 0D) and (EndDate <> 0D) then
                //             "Purch. Inv. Line".SetRange("Posting Date", startDate, EndDate)
                //         else
                //             if startDate <> 0D then
                //                 "Purch. Inv. Line".SetFilter("Posting Date", Format(startDate) + '..')
                //             else
                //                 if startDate <> 0D then
                //                     "Purch. Inv. Line".SetFilter("Posting Date", '..' + Format(EndDate));

                //         if "Purch. Inv. Line".Count = 0 then
                //             CurrReport.SKIP();
                //     end;
                // }
                trigger OnAfterGetRecord()
                begin
                    LineNo += 1;
                end;

                trigger OnPreDataItem()
                begin
                    LineNo := 0;
                    "Purchase Line".SetRange(Type, "Purchase Line".Type::Item);
                end;
            }

            trigger OnPreDataItem()
            begin
                RowNo := 0;

                "Purchase Header".SetFilter("Document Type", '%1', "Purchase Header"."Document Type"::Order);

                // if (startDate <> 0D) and (EndDate <> 0D) then
                //     "Purchase Header".SetRange("Posting Date", startDate, EndDate)
                // else
                //     if startDate <> 0D then
                //         "Purchase Header".SetFilter("Posting Date", Format(startDate) + '..')
                //     else
                //         if startDate <> 0D then
                //             "Purchase Header".SetFilter("Posting Date", '..' + Format(EndDate));

                if VendorNo <> '' then
                    "Purchase Header".SetFilter("Buy-from Vendor No.", VendorNo);

                DateFilter := Format(startDate) + '..' + Format(EndDate);
                if DateFilter <> '..' then
                    "Purchase Header".SetFilter("Posting Date", DateFilter);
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
                    field(Vendor_No; VendorNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor No.';
                        ToolTip = 'Enter the vendor number to filter the report.';
                        TableRelation = Vendor."No.";
                    }
                }
            }
        }
    }

    rendering
    {
        layout("PO Link Analysis.rdl")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\PO Link Analysis.rdl';
        }
    }

    var
        LineNo: Integer;
        ReportTxt: Label 'Purchase Order Link Analysis';
        RowNo: Integer;
        startDate: Date;
        endDate: Date;
        VendorNo: Code[20];
        DateFilter: Text;

        RcptAndInvQty: List of [Integer];
        DocNo: List of [Code[20]];
        DocDate: List of [Date];
        DocType: List of [Integer];


    local procedure InsertPostedDoc(): Integer
    var
        PurchRcptLine: Record "Purch. Rcpt. Line";
        PurchInvLine: Record "Purch. Inv. Line";
        TotalNo: Decimal;
    begin
        Clear(RcptAndInvQty);
        Clear(DocNo);
        Clear(DocDate);
        TotalNo := 0;
        Clear(PurchInvLine);
        Clear(PurchRcptLine);

        // Purchase Receipt Lines
        PurchRcptLine.SetRange("Order No.", "Purchase Line"."Document No.");
        PurchRcptLine.SetRange("Order Line No.", "Purchase Line"."Line No.");
        PurchRcptLine.SetFilter(Quantity, '<>%1', 0);
        PurchRcptLine.SetRange(Type, "Purchase Line".Type);
        PurchRcptLine.SetFilter("No.", "Purchase Line"."No.");
        if DateFilter <> '..' then
            PurchRcptLine.SetFilter("Posting Date", DateFilter);

        if PurchRcptLine.FindSet() then
            repeat
                TotalNo += 1;
                RcptAndInvQty.Add(PurchRcptLine.Quantity);
                DocNo.Add(PurchRcptLine."Document No.");
                DocDate.Add(PurchRcptLine."Posting Date");
                DocType.Add(1); // 1 for Receipt
            until PurchRcptLine.Next() = 0;


        // Purchase Invoice Lines
        PurchInvLine.SetRange("Order No.", "Purchase Line"."Document No.");
        PurchInvLine.SetRange("Order Line No.", "Purchase Line"."Line No.");
        PurchInvLine.SetFilter(Quantity, '<>%1', 0);
        PurchInvLine.SetRange(Type, "Purchase Line".Type);
        PurchInvLine.SetFilter("No.", "Purchase Line"."No.");
        if DateFilter <> '..' then
            PurchInvLine.SetFilter("Posting Date", DateFilter);
        if PurchInvLine.FindSet() then
            repeat
                TotalNo += 1;
                RcptAndInvQty.Add(PurchInvLine.Quantity);
                DocNo.Add(PurchInvLine."Document No.");
                DocDate.Add(PurchInvLine."Posting Date");
                DocType.Add(2); // 2 for Invoice
            until PurchInvLine.Next() = 0;

        exit(TotalNo);
    end;
}