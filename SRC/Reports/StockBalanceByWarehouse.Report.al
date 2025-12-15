report 50113 "Stock Balance By Warehouse"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Stock Balance By Warehouse Layout";

    dataset
    {
        dataitem(Integer; Integer)
        {
            DataItemTableView = sorting(Number);
            column(Code; Location_Code) { }
            column(Name; Loc_Name) { }
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(RowNo; RowNo) { }
            column(IsShow; IsShow) { }
            column(EndDate; EndDate) { }

            dataitem(Item; Item)
            {
                RequestFilterFields = "No.";

                column(No_; "No.") { }
                column(Description; Description) { }
                column(Unit_of_Measure_Id; "Base Unit of Measure") { }
                column(Item_Reference_Number; "Item Reference Number") { }
                column(Quuantity; Quantity) { }
                column(ReservedQty; ReservedQty) { }
                column(NetQty; NetQty) { }

                trigger OnAfterGetRecord()
                var
                    ItemLedgerEntry: Record "Item Ledger Entry";
                    SalesLine: Record "Sales Line";
                    JobPlanningLine: Record "Job Planning Line";
                    TransferLine: Record "Transfer Line";
                    LocationCode: Code[20];
                begin
                    RowNo += 1;
                    Quantity := 0;
                    ReservedQty := 0;
                    NetQty := 0;

                    if Location_Code = '' then
                        LocationCode := ''
                    else
                        LocationCode := Location_Code;

                    //calculate quantity
                    ItemLedgerEntry.Reset();
                    ItemLedgerEntry.SetRange("Item No.", "No.");

                    if EndDate <> 0D then
                        ItemLedgerEntry.SetFilter("Posting Date", '..%1', EndDate);

                    ItemLedgerEntry.SetRange("Location Code", LocationCode);

                    if ItemLedgerEntry.FindSet() then
                        repeat
                            Quantity += ItemLedgerEntry.Quantity;
                        until ItemLedgerEntry.Next() = 0;

                    //caclulate reserved quantity
                    SalesLine.Reset();
                    SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
                    SalesLine.SetRange(Type, SalesLine.Type::Item);
                    SalesLine.SetRange("No.", "No.");
                    SalesLine.SetRange("Location Code", LocationCode);

                    if SalesLine.FindSet() then
                        repeat
                            ReservedQty += SalesLine."Outstanding Quantity";
                        until SalesLine.Next() = 0;

                    TransferLine.Reset();
                    TransferLine.SetRange("Item No.", "No.");
                    TransferLine.SetRange("Transfer-from Code", LocationCode);
                    TransferLine.SetFilter("Outstanding Quantity", '<>%1', 0);
                    if TransferLine.FindSet() then
                        repeat
                            ReservedQty += TransferLine."Outstanding Quantity";
                        until TransferLine.Next() = 0;


                    JobPlanningLine.Reset();
                    JobPlanningLine.SetRange(Type, JobPlanningLine.Type::Item);
                    JobPlanningLine.SetRange("No.", "No.");
                    JobPlanningLine.SetRange("Location Code", LocationCode);
                    if JobPlanningLine.FindSet() then
                        repeat
                            ReservedQty += JobPlanningLine."Reserved Quantity";
                        until JobPlanningLine.Next() = 0;

                    

                    //calculate net quantity
                    NetQty := Quantity - ReservedQty;

                    if (Quantity = 0) and (ReservedQty = 0) and (NetQty = 0) then
                        CurrReport.Skip()
                    // else
                    //     TotalLines := 1;
                end;

                trigger OnPreDataItem()
                begin
                    RowNo := 0;
                    // TotalLines := 0;
                    IsShow := true;
                end;

                trigger OnPostDataItem()
                begin
                    // IsShow := TotalLines <> 0;
                end;
            }


            trigger OnAfterGetRecord()
            begin
                if Number = 1 then begin
                    Location_Code := '';
                    Loc_Name := '';
                end
                else begin
                    Location_Code := Location.Code;
                    Loc_Name := Location.Name;
                    Location.Next();
                end;
            end;

            trigger OnPreDataItem()
            begin
                Location.SetRange("Use As In-Transit", False);
                if LocationFilter <> '' then
                    Location.SetFilter(Code, LocationFilter);
                if Location.FindSet() then
                    TotalLocation := Location.Count() + 1;
                Integer.SetRange(Number, 1, TotalLocation);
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
                    field(EDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for the report.';
                    }
                    field(LocationFilter; LocationFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Location';
                        ToolTip = 'Location';
                        TableRelation = Location;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Stock Balance By Warehouse Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock Balance By Warehouse(RDLC).rdl';
        }
    }

    // trigger OnPreReport()
    // begin

    // end;

    var
        Location: Record Location;
        LocationFilter: Text;
        Location_Code: Code[200];
        Loc_Name: Text[100];
        TotalLocation: Integer;
        Quantity: Decimal;
        ReservedQty: Decimal;
        NetQty: Decimal;
        RowNo: Integer;
        // TotalLines: Integer;
        IsShow: Boolean;
        EndDate: Date;
        ReportTxt: Label 'Stock Balance By Warehouse';
}