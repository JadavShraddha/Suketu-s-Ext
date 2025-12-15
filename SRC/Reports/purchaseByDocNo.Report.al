report 50103 "Purchase By Doc No"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Purchase By Doc No(RDLC)";
    Caption = 'Purchase By Doc No';
    dataset
    {
        dataitem("Purch. Inv. Header"; "Purch. Inv. Header")
        {
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName()) { }
            column(No_; "No.") { }
            column(Posting_Date; "Posting Date") { }
            column(Buy_from_Vendor_No_; "Buy-from Vendor No.") { }
            column(Buy_from_Vendor_Name; "Buy-from Vendor Name") { }
            column(Amount; TtlPurchAmt) { }
            column(Amount_Including_VAT; TtlInvAmt) { }
            column(VAT; TtlVatAmt) { }
            // column(Amount; Amount) { }
            // column(Amount_Including_VAT; "Amount Including VAT") { }
            // column(VAT; "Amount Including VAT" - Amount) { }
            column(totalQuantity; totalQuantity) { }
            column(rowNumber; rowNumber) { }
            column(Your_Reference; "Your Reference") { }
            column(Invoice_No_; "Vendor Invoice No.") { }
            column(Paid_Ref; "Payment Method Code") { }
            column(BAYAN; "BAYAN No.") { }
            column(StartDate; StartDate) { }
            column(EndDate; EndDate) { }
            column(DateFilter; DateFilter) { }
            column(Order_No_; "Order No.") { }
            column(VendorNo; VendorNo) { }
            column(InvoiceNo; InvoiceNo) { }
            column(ItemFilter; ItemFilter) { }
            column(GroupFilter; GroupFilter) { }
            dataitem("Purch. Rcpt. Header"; "Purch. Rcpt. Header")
            {
                DataItemLink = "Order No." = field("Order No.");

                column(GRN_No_; "No.") { }
                column(GRN_Date; "Posting Date") { }

                trigger OnPreDataItem()
                var
                    PostingDesNo: Text;
                begin
                    PostingDesNo := "Purch. Inv. Header"."Posting Description".Split(' ').Get(1);

                    if ("Purch. Inv. Header"."Posting Description" <> '') then
                        if ("Order No." <> '') and (PostingDesNo = "Order No.") then
                            "Purch. Rcpt. Header".SetRange("Posting Description", "Purch. Inv. Header"."Posting Description");

                    if DateFilter <> '..' then
                        "Purch. Rcpt. Header".SetFilter("Posting Date", DateFilter);
                end;
            }

            trigger OnPreDataItem()
            begin
                rowNumber := 1;

                DateFilter := Format(StartDate) + '..' + Format(EndDate);
                if DateFilter <> '..' then
                    "Purch. Inv. Header".SetFilter("Posting Date", DateFilter);

                if VendorNo <> '' then
                    "Purch. Inv. Header".SetFilter("Buy-from Vendor No.", VendorNo);

                if InvoiceNo <> '' then
                    "Purch. Inv. Header".SetFilter("No.", InvoiceNo);
            end;

            trigger OnAfterGetRecord()
            var
                PurchInvLine: Record "Purch. Inv. Line";
            begin
                Clear(totalQuantity);

                Clear(totalQuantity);
                Clear(TtlPurchAmt);
                Clear(TtlVatAmt);
                Clear(TtlInvAmt);
                Clear(PurchInvLine);
                PurchInvLine.SetFilter("Document No.", '%1', "Purch. Inv. Header"."No.");
                PurchInvLine.SetRange(Type, PurchInvLine.Type::Item);

                if ItemFilter <> '' then
                    PurchInvLine.SetFilter("No.", ItemFilter);

                if GroupFilter <> '' then
                    PurchInvLine.SetFilter("Item Category Code", GroupFilter);

                if PurchInvLine.FindSet() then
                    repeat
                        TtlPurchAmt += PurchInvLine.Amount;
                        TtlVatAmt += (PurchInvLine."Amount Including VAT" - PurchInvLine.Amount);
                        TtlInvAmt += PurchInvLine."Amount Including VAT";
                        totalQuantity += PurchInvLine.Quantity;
                    until PurchInvLine.Next() = 0;

                if totalQuantity <> 0 then
                    rowNumber += 1
                else
                    CurrReport.Skip();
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
                group("Period Filter")
                {
                    field(Start_Date; StartDate)
                    {
                        Caption = 'Start Date';
                        Visible = true;
                        ToolTip = 'Specifies the date from which the report or batch job processes information.';
                    }
                    field(End_Date; EndDate)
                    {
                        Caption = 'End Date';
                        Visible = true;
                        ToolTip = 'Specifies the End date till  which the report or batch job processes information.';
                    }
                    field(VendorNo; VendorNo)
                    {
                        Caption = 'Vendor No.';
                        ToolTip = 'Specifies the Vendor No. for which the report or batch job processes information.';
                        TableRelation = Vendor."No.";
                    }
                    field(InvoiceNo; InvoiceNo)
                    {
                        Caption = 'Purch. Doc No.';
                        ToolTip = 'Specifies the Invoice No. for which the report or batch job processes information.';
                        TableRelation = "Purch. Inv. Header"."No.";
                    }
                    field(ItemFilter; ItemFilter)
                    {
                        Caption = 'Item Filter';
                        ToolTip = 'Specifies the Item Filter for which the report or batch job processes information.';
                        TableRelation = Item."No.";
                    }
                    field(GroupFilter; GroupFilter)
                    {
                        Caption = 'Item Group Filter';
                        ToolTip = 'Specifies the Item Group Filter for which the report or batch job processes information.';
                        TableRelation = "Item Category"."Code";
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Purchase By Doc No(RDLC)")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Purchase By Doc No.rdl';
            Caption = 'Purchase By Doc No';
        }
    }

    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
    begin
        //change the item category filter to include child categories
        if GroupFilter <> '' then
            GroupFilter := ReportHandler.CreateItemCategoryFilter(GroupFilter).Substring(2);
    end;

    var
        StartDate: Date;
        EndDate: Date;
        VendorNo: Text;
        InvoiceNo: Text;
        totalQuantity: Integer;
        TtlPurchAmt, TtlVatAmt, TtlInvAmt : Decimal;
        rowNumber: Integer;
        DateFilter: Text;
        ItemFilter: Text;
        GroupFilter: Text;
}