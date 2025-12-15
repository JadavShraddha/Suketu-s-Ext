report 50116 "Chassis Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Chassis Report";
    Caption = 'Serial No wise Stock';

    dataset
    {
        dataitem("Item Ledger Entry"; "Item Ledger Entry")
        {
            // DataItemTableView = where("Remaining Quantity" = filter(> 0), "Serial No." = filter(<> ''));
            DataItemTableView = sorting("Item No.", "Serial No.");
            RequestFilterFields = "Serial No.", "Location Code", "Batch No.";

            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(RowNo; RowNo) { }
            column(ItemNo; "Item No.") { }
            column(Description; Description) { }
            column(ItemDescription; ItemDescription) { }
            column(SerialNo; "Serial No.") { }
            column(RemainingQty; "Remaining Quantity") { }
            column(UnitCost; unitCost) { }
            column(LocationCode; "Location Code") { }
            column(LocationName; LocationName) { }
            column(PostingDate; "Posting Date") { }
            column(Variant_Code; "Variant Code") { }
            column(Batch_No; Batch_No) { }
            column(SDate; SDate) { }
            column(EDate; EDate) { }

            trigger OnAfterGetRecord()
            var
                Item: Record Item;
                Location: Record Location;
            begin
                // if ("Item Ledger Entry"."Remaining Quantity" > 0) and ("Item Ledger Entry"."Serial No." <> '') then
                RowNo += 1;
                Batch_No := "Item Ledger Entry"."Batch No.";
                // Get item description (optional if not already in table)
                Item.Reset();
                if Item.Get("Item Ledger Entry"."Item No.") then begin
                    ItemDescription := Item.Description;
                    unitCost := Item."Unit Cost" * "Item Ledger Entry"."Remaining Quantity";
                end;

                Clear(Location);
                clear(LocationName);
                if Location.Get("Item Ledger Entry"."Location Code") then
                    LocationName := Location.Name;
            end;

            trigger OnPreDataItem()
            var
                SerialNoFilter: Text;
            begin
                RowNo := 0;
                "Item Ledger Entry".SetFilter("Remaining Quantity", '>0');
                SerialNoFilter := "Item Ledger Entry".GetFilter("Serial No.");
                if SerialNoFilter = '' then
                    "Item Ledger Entry".SetFilter("Serial No.", '<>%1', '');

                if itemFilter <> '' then
                    "Item Ledger Entry".SetFilter("Item No.", '%1', itemFilter);

                if (sDate <> 0D) and (EDate <> 0D) then
                    "Item Ledger Entry".SetRange("Posting Date", sDate, EDate)
                else
                    if sDate <> 0D then
                        "Item Ledger Entry".SetFilter("Posting Date", Format(sDate) + '..')
                    else
                        if sDate <> 0D then
                            "Item Ledger Entry".SetFilter("Posting Date", '..' + Format(EDate));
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
                    field(itemFilter; itemFilter)
                    {
                        Caption = 'Item';
                        ToolTip = 'Item';
                        ApplicationArea = all;
                        Visible = true;
                        TableRelation = Item;
                    }
                }
                group("Date Filter")
                {
                    field(StartDate; SDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Start Date';
                    }
                    field(EndDate; EDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'End Date';
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Chassis Report")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\ChassisReport.rdl';
        }
    }
    var
        ItemDescription: Text[100];
        RowNo: Integer;
        unitCost: Decimal;
        itemFilter: Code[200];
        SDate, EDate : Date;
        Batch_No: Text[20];
        LocationName: Text[50];
}