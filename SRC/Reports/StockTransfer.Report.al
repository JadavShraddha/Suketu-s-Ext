report 50117 "Stock Transfer"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Stock Transfer Report Layout";

    dataset
    {
        dataitem("Transfer Shipment Header"; "Transfer Shipment Header")
        {
            DataItemTableView = sorting("No.");

            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(RowNo; RowNo) { }
            column(Order_No_; "Transfer Order No.") { }
            column(PostingDateFilter; PostingDateFilter) { }
            column(ItemFilter; ItemFilter) { }
            column(LocationFilter; LocationFilter) { }

            // ================= SHIPMENT LINES =================
            dataitem("Transfer Shipment Line"; "Transfer Shipment Line")
            {
                DataItemLink = "Transfer Order No." = field("Transfer Order No.");
                DataItemTableView = sorting("Document No.", "Line No.");

                column(Shipment_Doc; "Document No.") { }
                column(Transfer_Order_No_; "Transfer Order No.") { }
                column(From_Date; "Shipment Date") { }
                column(From_Loc; "Transfer-from Code") { }
                column(FromItemNo; "Item No.") { }
                column(From_Item_Dec; Description) { }
                column(From_Item_Ref; From_Item_Ref) { }
                column(From_Qty; Quantity) { }
                column(From_Stock_Value; Quantity * unitcost) { }

                dataitem("From Item Ledger Entry"; "Item Ledger Entry")
                {
                    DataItemLink = "Document No." = field("Document No."),
                                   "Item No." = field("Item No.");
                    DataItemTableView = sorting("Entry No.");

                    column(FromSerialNo; "Serial No.") { }

                    trigger OnPreDataItem()
                    begin
                        "From Item Ledger Entry".SetRange("Entry Type", "From Item Ledger Entry"."Entry Type"::Transfer);
                        "From Item Ledger Entry".SetRange("Document Type", "From Item Ledger Entry"."Document Type"::"Transfer Shipment");
                    end;
                }

                trigger OnAfterGetRecord()
                var
                    Item: Record Item;
                begin
                    Clear(From_Item_Ref);
                    if Item.Get("Item No.") then begin
                        From_Item_Ref := Item."Item Reference Number";
                        unitcost := Item."Unit Cost";
                    end;

                    // SUM SHIPPED QTY
                    TotalShippedQty += Quantity;
                end;

                trigger OnPreDataItem()
                begin
                    if ItemFilter <> '' then
                        "Transfer Shipment Line".SetFilter("Item No.", ItemFilter);

                    TotalShippedQty := 0;
                end;
            }

            // ================= RECEIPT LINES =================
            dataitem("Transfer Receipt Line"; "Transfer Receipt Line")
            {
                DataItemLink = "Transfer Order No." = field("Transfer Order No.");
                DataItemTableView = sorting("Document No.", "Line No.");

                column(Receipt_Doc_No; "Document No.") { }
                column(To_Date; "Receipt Date") { }
                column(Transfer_to_Code; "Transfer-to Code") { }
                column(To_Loc; "Transfer-to Code") { }
                column(ToItemNo; "Item No.") { }
                column(To_Item_Dec; Description) { }
                column(To_Item_Ref; To_Item_Ref) { }
                column(To_Qty; Quantity) { }
                column(To_Stock_Value; Quantity * unitcost) { }
                column(Status; Status) { }

                dataitem("To Item Ledger Entry"; "Item Ledger Entry")
                {
                    DataItemLink = "Document No." = field("Document No."),
                                   "Item No." = field("Item No.");
                    DataItemTableView = sorting("Entry No.");

                    column(ToSerialNo; "Serial No.") { }

                    trigger OnPreDataItem()
                    begin
                        "To Item Ledger Entry".SetRange("Entry Type", "To Item Ledger Entry"."Entry Type"::Transfer);
                        "To Item Ledger Entry".SetRange("Document Type", "To Item Ledger Entry"."Document Type"::"Transfer Receipt");
                    end;
                }

                trigger OnAfterGetRecord()
                var
                    Item: Record Item;
                begin
                    Clear(To_Item_Ref);
                    if Item.Get("Item No.") then begin
                        To_Item_Ref := Item."Item Reference Number";
                        unitcost := Item."Unit Cost";
                    end;

                    // SUM RECEIVED QTY
                    TotalReceivedQty += Quantity;

                    // STATUS BASED ON QTY
                    if TotalReceivedQty < TotalShippedQty then
                        Status := Status::Partial
                    else
                        Status := Status::Closed;
                end;

                trigger OnPreDataItem()
                begin
                    if ItemFilter <> '' then
                        "Transfer Receipt Line".SetFilter("Item No.", ItemFilter);

                    TotalReceivedQty := 0;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                if OrderNoList.Contains("Transfer Order No.") then
                    CurrReport.Skip();

                OrderNoList.Add("Transfer Order No.");
            end;

            trigger OnPreDataItem()
            begin
                if LocationFilter <> '' then
                    "Transfer Shipment Header".SetFilter("Transfer-from Code", LocationFilter);

                if PostingDateFilter <> '' then
                    "Transfer Shipment Header".SetFilter("Shipment Date", PostingDateFilter);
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
                group(Filters)
                {
                    field(ItemFilter; ItemFilter)
                    {
                        Caption = 'Item No.';
                        ApplicationArea = All;
                        TableRelation = Item."No.";
                    }
                    field(LocationFilter; LocationFilter)
                    {
                        Caption = 'Location';
                        ApplicationArea = All;
                        TableRelation = Location.Code;
                    }
                    field(StartDate; StartDate)
                    {
                        Caption = 'Start Date';
                        ApplicationArea = All;
                    }
                    field(EndDate; EndDate)
                    {
                        Caption = 'End Date';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Stock Transfer Report Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock Transfer(RDLC).rdl';
        }
    }

    trigger OnPreReport()
    begin
        if (StartDate <> 0D) and (EndDate <> 0D) then
            PostingDateFilter := Format(StartDate) + '..' + Format(EndDate)
        else if StartDate <> 0D then
            PostingDateFilter := Format(StartDate) + '..'
        else if EndDate <> 0D then
            PostingDateFilter := '..' + Format(EndDate);
    end;

    var
        OrderNoList: List of [Code[20]];
        To_Item_Ref, From_Item_Ref: Code[20];
        Status: Option Partial, Closed;
        ReportTxt: Label 'Stock Transfer';
        RowNo: Integer;
        LocationFilter: Text[50];
        PostingDateFilter: Text;
        ItemFilter: Text;
        unitcost: Decimal;
        StartDate, EndDate: Date;

        // NEW QTY VARIABLES
        TotalShippedQty: Decimal;
        TotalReceivedQty: Decimal;
}
