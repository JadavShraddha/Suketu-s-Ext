report 50133 "Stock Analysis by Batch"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = StockAnalysisByBatchLayout;

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.", "Item Category Code";
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(WHLocation_Filter; WHLocation_Filter) { }
            column(TotalQty; TotalQty) { }
            column(TotalValue; TotalValue) { }
            column(DateFilter; DateFilter) { }

            dataitem(Batch_Dataitem; Integer)
            {
                DataItemTableView = sorting(Number);
                dataitem(Location_DI; Integer)
                {
                    DataItemTableView = sorting(Number);
                    dataitem(Date_Integer; Integer)
                    {
                        DataItemTableView = sorting(Number);
                        dataitem(Integer; Integer)
                        {
                            DataItemTableView = sorting(Number);
                            column(Number; Number) { }
                            column(BatchNo; BatchNo) { }
                            column(Item_Name; Item.Description) { }
                            column(Item_No; Item."No.") { }
                            column(Qty; Qty) { }
                            column(Rate; Rate) { }
                            column(Stock_Value; Stock_Value) { }
                            column(Manu_Date; UniqueManDateList.Get(Integer.Number)) { }
                            column(Item_Ref_No; Item."Item Reference Number") { }
                            column(Location; location) { }
                            column(LocationName; locationName) { }

                            trigger OnAfterGetRecord()
                            var
                                ILE: Record "Item Ledger Entry";
                            begin
                                Clear(Qty);
                                Clear(Rate);
                                Clear(Stock_Value);

                                ILE.SetRange("Item No.", Item."No.");
                                ILE.SetRange("Batch No.", BatchNo);
                                ILE.SetRange("Location Code", Location);
                                if UniqueManDateList.Get(Integer.Number) <> 0D then
                                    ILE.SetRange("Mfg. Date", UniqueManDateList.Get(Integer.Number));
                                // ILE.SetFilter("Manufacturing Date", UniqueBatchList.Get(Integer.Number));
                                ILE.SetFilter("Posting Date", DateFilter);

                                if ILE.FindSet() then
                                    repeat
                                        ILE.CalcFields("Cost Amount (Actual)");
                                        Qty += ILE.Quantity;
                                        Stock_Value += ILE."Cost Amount (Actual)";
                                    // Rate += (ILE."Cost Amount (Actual)" / ILE.Quantity);
                                    until ILE.Next() = 0;

                                if Qty <> 0 then
                                    Rate := Stock_Value / Qty;
                                if Qty = 0 then
                                    Stock_Value := 0;

                                TotalQty += Qty;
                                TotalValue += Stock_Value;
                            end;

                            trigger OnPreDataItem()
                            begin
                                Integer.SetRange(Number, 1, 1);
                            end;
                        }

                        trigger OnPreDataItem()
                        var
                            ILE: Record "Item Ledger Entry";
                        begin
                            Clear(UniqueManDateList);
                            ILE.SetFilter("Batch No.", BatchNo);
                            ILE.SetFilter("Item No.", Item."No.");
                            ILE.SetFilter("Location Code", Location);
                            ILE.SetFilter("Posting Date", DateFilter);
                            if ILE.FindSet() then
                                repeat
                                    if not UniqueManDateList.Contains(ILE."Mfg. Date") then
                                        UniqueManDateList.Add(ILE."Mfg. Date");
                                until ILE.Next() = 0;

                            // UniqueManDateList.Add(0D); // Add a zero date for blank manufacturing date
                            Date_Integer.SetRange(Number, 1, UniqueManDateList.Count());
                        end;
                    }

                    trigger OnAfterGetRecord()
                    var
                        Loc: Record Location;
                    begin
                        // if Number = 1 then begin
                        //     Location := '';
                        //     LocationName := '';
                        //     LocationRec.FindSet();
                        // end
                        // else begin
                        //     Location := LocationRec.Code;
                        //     LocationName := LocationRec.Name;
                        //     LocationRec.Next();
                        // end;
                        Clear(LocationName);
                        Location := UniqueLocationList.Get(Location_DI.Number);
                        if Loc.Get(Location) then
                            LocationName := Loc.Name;
                    end;

                    trigger OnPreDataItem()
                    var
                        TotalLoc: Integer;
                        ILE: Record "Item Ledger Entry";
                    begin
                        // if WHLocation_Filter <> '' then
                        //     LocationRec.SetFilter(Code, '=%1', WHLocation_Filter);
                        // if LocationRec.FindSet() then
                        //     TotalLoc := LocationRec.Count();

                        // Location_DI.SetRange(Number, 1, TotalLoc + 1);


                        Clear(UniqueLocationList);
                        ILE.SetFilter("Batch No.", BatchNo);
                        ILE.SetFilter("Item No.", Item."No.");
                        ILE.SetFilter("Posting Date", DateFilter);
                        if WHLocation_Filter <> '' then
                            ILE.SetFilter("Location Code", WHLocation_Filter);
                        if ILE.FindSet() then
                            repeat
                                if not UniqueLocationList.Contains(ILE."Location Code") then
                                    UniqueLocationList.Add(ILE."Location Code");
                            until ILE.Next() = 0;

                        TotalLoc := UniqueLocationList.Count();
                        Location_DI.SetRange(Number, 1, TotalLoc);
                    end;
                }


                trigger OnAfterGetRecord()
                begin
                    BatchNo := UniqueBatchList.Get(Batch_Dataitem.Number);
                end;

                trigger OnPreDataItem()
                var
                    ILE: Record "Item Ledger Entry";
                begin
                    Clear(UniqueBatchList);
                    ILE.SetFilter("Item No.", Item."No.");
                    ILE.SetFilter("Posting Date", DateFilter);
                    if BatchNoFilter <> '' then
                        ILE.SetFilter("Batch No.", BatchNoFilter);
                    if WHLocation_Filter <> '' then
                        ILE.SetFilter("Location Code", WHLocation_Filter);

                    if ILE.FindSet() then
                        repeat
                            if not UniqueBatchList.Contains(ILE."Batch No.") then
                                UniqueBatchList.Add(ILE."Batch No.");
                        until ILE.Next() = 0;

                    Batch_Dataitem.SetRange(Number, 1, UniqueBatchList.Count());
                end;
            }
        
            trigger OnPreDataItem()
            begin
                if FilterWithChild <> '' then
                    Item.SetFilter("Item Category Code", FilterWithChild);
            end;
        }
    }

    requestpage
    {
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        layout
        {
            area(Content)
            {
                group(DateFilter)
                {
                    Caption = 'Date Filter';
                    field(sDate; sDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Start Date';
                    }
                    field(eDate; eDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'End Date';
                    }
                    field(WHLocation_Filter; WHLocation_Filter)
                    {
                        ApplicationArea = All;
                        Caption = 'Location';
                        ToolTip = 'Location';
                        TableRelation = Location.Code;
                    }
                    field(BatchNoFilter; BatchNoFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Batch No';
                        ToolTip = 'Batch No';
                    }
                }
            }
        }
    }

    rendering
    {
        layout(StockAnalysisByBatchLayout)
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock Analysis by Batch.rdl';
        }
    }

    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
    begin
        if (sDate <> 0D) and (eDate <> 0D) then
            DateFilter := Format(sDate) + '..' + Format(eDate)
        else if (sDate <> 0D) and (eDate = 0D) then
            DateFilter := Format(sDate) + '..'
        else if (sDate = 0D) and (eDate <> 0D) then
            DateFilter := '..' + Format(eDate)
        else
            DateFilter := '';

        Clear(TotalQty);
        Clear(TotalValue);


        //change the item category filter to include child categories
        ItemFilter2 := Item.GetFilter("Item Category Code");
        if ItemFilter2 <> '' then
            FilterWithChild := ReportHandler.CreateItemCategoryFilter(ItemFilter2).Substring(2);
    end;

    var
        ReportTxt: Label 'Stock Analysis by Batch';
        sDate, eDate : date;
        RowNo: Integer;
        DateFilter: Text[100];
        BatchNo: Text[20];
        Qty: Decimal;
        Rate: Decimal;
        Stock_Value: Decimal;
        Location: Code[20];
        LocationName: Code[100];
        UniqueBatchList: List of [Text];
        UniqueManDateList: List of [Date];
        WHLocation_Filter: Code[20];
        BatchNoFilter: Code[20];
        LocationRec: Record Location;
        UniqueLocationList: List of [Text];
        TotalQty, TotalValue : Decimal;
        FilterWithChild: Text;
        ItemFilter2: Text;
}