report 50118 "Open deliveries"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Open Deliveries';
    DefaultRenderingLayout = "WH Shipment Report Layout";

    dataset
    {
        dataitem("Warehouse Shipment Header"; "Warehouse Shipment Header")
        {
            RequestFilterFields = "No.", "Location Code";
            column(No_; "No.") { }
            column(CustomerNo; CustomerNo) { }
            column(CustomerName; CustomerName) { }
            column(Location_Code; "Location Code") { }
            column(Posting_Date; "Posting Date") { }
            column(Status; Status) { }
            column(ReportTxt; ReportTxt) { }
            column(RowNo; RowNo) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(ShowDetails; IsShow) { }

            dataitem("Warehouse Shipment Line"; "Warehouse Shipment Line")
            {
                DataItemLink = "No." = field("No.");
                RequestFilterFields = "Item No.";

                column(Line_No_; "No.") { }
                column(Source_Document; "Source Document") { }
                column(Source_No; "Source No.") { }
                column(Item_No_; "Item No.") { }
                column(Description; Description) { }
                column(Quantity; Quantity) { }
                column(Qty__Shipped; "Qty. Shipped") { }
                column(Qty__Outstanding; "Qty. Outstanding") { }

                trigger OnAfterGetRecord()
                begin
                    RowNo += 1;
                end;
            }

            trigger OnAfterGetRecord()
            var
                Customer: Record Customer;
                SalesOrder: Record "Sales Header";
                WarehouseShipmentLine: Record "Warehouse Shipment Line";
            begin
                if WarehouseShipmentLine.Get("No.", 10000) then
                    if SalesOrder.Get(WarehouseShipmentLine."Source Document", WarehouseShipmentLine."Source No.") then
                        if Customer.Get(SalesOrder."Bill-to Customer No.") then begin
                            CustomerNo := Customer."No.";
                            CustomerName := Customer.Name;
                        end;
            end;

            trigger OnPreDataItem()
            begin
                // "Warehouse Shipment Header".SetFilter(Status, '%1', "Warehouse Shipment Header"."Status"::Open);
                RowNo := 0;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        // layout
        // {
        //     area(Content)
        //     {
        //         group(GroupName)
        //         {
        //             field(ShowDetails; IsShow)
        //             {
        //                 ApplicationArea = All;
        //                 Caption = 'Show Details';
        //                 ToolTip = 'Check to show detailed information.';
        //             }
        //         }
        //     }
        // }
    }

    rendering
    {
        layout("WH Shipment Report Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Open deliveries.rdl';
        }
    }

    var
        IsShow: Boolean;
        RowNo: Integer;
        CustomerNo: Code[20];
        CustomerName: Text[100];
        ReportTxt: Label 'Open deliveries';
}