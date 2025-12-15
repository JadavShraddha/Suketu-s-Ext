report 50150 "Stock On Transit"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = StockOnTransitLayout;
    
    dataset
    {
        dataitem("Transfer Line";"Transfer Line")
        {
            DataItemTableView = sorting("Item No.","Line No.");
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(RowNo; RowNo) { }
            column(DateFilter;DateFilter){}
            column(ItemFilter;ItemFilter){}
            column(LocationFilter;LocationFilter){}
            column(ItemGroupFilter;ItemGroupFilter){}

            column(Document_No_;"Document No."){}
            column(Item_No_;"Item No."){}
            column(Line_No_;"Line No."){}
            column(Description;Description){}
            column(Transfer_from_Code;"Transfer-from Code"){}
            column(Transfer_to_Code;"Transfer-to Code"){}
            // column(Quantity; "Quantity Shipped" - "Quantity Received"){}

            dataitem("Transfer Shipment Line";"Transfer Shipment Line")
            {
                DataItemLink = "Transfer Order No." = field("Document No."), "Item No." = field("Item No.");

                column(Shipment_No_; "Document No."){}
                column(Quantity;Quantity){}

                trigger OnAfterGetRecord()
                var
                    ILE: Record "Item Ledger Entry";
                begin
                    ILE.SetFilter("Document No.", "Document No.");
                    ILE.SetRange("Posting Date",  "Transfer Shipment Line"."Shipment Date");
                    ILE.SetFilter("Item No.", "Item No.");
                    ILE.SetFilter(Open, '%1', true);
                    if ILE.IsEmpty() then
                        CurrReport.Skip();
                    rowNo += 1;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                if "Quantity Shipped" <= "Quantity Received" then
                    CurrReport.Skip();
            end;

            trigger OnPreDataItem()
            begin
                rowNo := 0;

                if (StartDate <> 0D) and (EndDate <> 0D) then
                    DateFilter := Format(StartDate) + '..' + Format(EndDate)
                else
                    if StartDate <> 0D then
                        DateFilter := Format(StartDate) + '..'
                    else
                        if EndDate <> 0D then
                            DateFilter := '..' + Format(EndDate);


                if DateFilter <> '' then
                    "Transfer Line".SetFilter("Shipment Date", DateFilter);

                if ItemFilter <> '' then
                    "Transfer Line".SetFilter("Item No.", ItemFilter);

                if LocationFilter <> '' then
                    "Transfer Line".SetFilter("Transfer-from Code", LocationFilter);

                //Item Group Filter Pending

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
                    field("Start Date"; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the start date for the report.';
                    }
                    field("End Date"; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for the report.';
                    }
                    field("Item Filter"; ItemFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Filter';
                        ToolTip = 'Specifies the item filter for the report.';
                        TableRelation = Item."No.";
                    }
                    field("Location Filter"; LocationFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Location Filter';
                        ToolTip = 'Specifies the location filter for the report.';
                        TableRelation = Location.Code;
                    }
                    field("Item Group Filter"; ItemGroupFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Group Filter';
                        ToolTip = 'Specifies the item group filter for the report.';
                        TableRelation = "Item Category".Code;
                    }
                }
            }
        }
    }
    
    rendering
    {
        layout("StockOnTransitLayout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock On Transit.rdl';
        }
    }
    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
    begin
        //change the item category filter to include child categories
        if ItemGroupFilter <> '' then
            ItemGroupFilter := ReportHandler.CreateItemCategoryFilter(ItemGroupFilter).Substring(2);
    end;
    var
        StartDate, EndDate: Date;
        rowNo: Integer;
        
        DateFilter: Text;
        ItemFilter: Text;
        LocationFilter: Text;
        ItemGroupFilter: Text;
}