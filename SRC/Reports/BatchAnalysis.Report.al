report 50137 "Batch Analysis"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = BatchAnalysisLayout;

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(sDate; sDate) { }
            column(eDate; eDate) { }
            column(RowNo; RowNo) { }
            column(No_; "No.") { }
            column(Item_Description; Description) { }
            column(Item_Reference_Number; "Item Reference Number") { }
            column(itemhide; itemhide) { }

            dataitem(Integer; Integer)
            {
                DataItemTableView = sorting(Number);
                column(Batch_Name; Batch) { }
                column(Qty_0_30; QuantityList[1]) { }
                column(Qty_31_60; QuantityList[2]) { }
                column(Qty_61_90; QuantityList[3]) { }
                column(Qty_91_120; QuantityList[4]) { }
                column(Qty_121_150; QuantityList[5]) { }
                column(Qty_151_180; QuantityList[6]) { }
                column(Qty_181_360; QuantityList[7]) { }
                column(Qty_GT_360; QuantityList[8]) { }
                column(Qty_Total; QuantityList[9]) { }

                column(Value_0_30; ValueList[1]) { }
                column(Value_31_60; ValueList[2]) { }
                column(Value_61_90; ValueList[3]) { }
                column(Value_91_120; ValueList[4]) { }
                column(Value_121_150; ValueList[5]) { }
                column(Value_151_180; ValueList[6]) { }
                column(Value_181_360; ValueList[7]) { }
                column(Value_GT_360; ValueList[8]) { }
                column(Value_Total; ValueList[9]) { }

                dataitem(Item_Sub_Total; Integer)
                {
                    DataItemTableView = sorting(Number);

                    column(Number; Number) { }
                    column(linehide; linehide) { }
                    trigger OnPreDataItem()
                    begin
                        Item_Sub_Total.SetRange(Number, 1, 1);
                    end;
                }

                trigger OnAfterGetRecord()
                var
                    ILE: Record "Item Ledger Entry";
                    i: Integer;
                    DateValue: Text;
                begin
                    Clear(Batch);
                    Batch := BatchList.Get(Number);
                    Clear(QuantityList);
                    Clear(ValueList);

                    for i := 1 to DateDic.Count do begin
                        ILE.SetFilter("Item No.", '%1', Item."No.");
                        ILE.SetFilter("Batch No.", '=%1', Batch);
                        DateValue := DateDic.Values.Get(i);
                        if DateValue = '' then
                            break;
                        ILE.SetFilter("Posting Date", DateValue);

                        if ILE.FindSet() then
                            repeat
                                ILE.CalcFields("Cost Amount (Actual)");
                                QuantityList[i] += ILE.Quantity;
                                ValueList[i] += ILE."Cost Amount (Actual)";
                            until ILE.Next() = 0;
                    end;

                    //Total for batch
                    for i := 1 to 8 do begin
                        QuantityList[9] += QuantityList[i];
                        ValueList[9] += ValueList[i];
                    end;

                    linehide := true;
                    for i := 1 to 8 do
                        if QuantityList[i] <> 0 then begin
                            linehide := false;
                            break;
                        end;
                end;

                trigger OnPreDataItem()
                var
                    ItemLedgerEntry: Record "Item Ledger Entry";
                begin
                    Clear(BatchList);
                    ItemLedgerEntry.SetFilter("Item No.", '%1', Item."No.");
                    ItemLedgerEntry.SetFilter("Batch No.", '<>%1', '');
                    if ItemLedgerEntry.FindSet() then
                        repeat
                            // if ItemLedgerEntry."Batch No." <> '' then
                                if not BatchList.Contains(ItemLedgerEntry."Batch No.") then
                                    BatchList.Add(ItemLedgerEntry."Batch No.");
                        until ItemLedgerEntry.Next() = 0;

                    if not BatchList.Contains('Blank') then
                        BatchList.Add('Blank');

                    if BatchList.Count <> 0 then
                        Integer.SetRange(Number, 1, BatchList.count);
                end;

                // trigger OnPostDataItem()
                // var
                //     i: Integer;
                // begin
                //     itemhide := true;
                //     if totalblankline > 0 then
                //         itemhide := false;
                // end;
            }
            trigger OnPreDataItem()
            var
                TempSDate: Date;
                TempEDate: Date;
                i: Integer;
                DateFilter: Text;
            begin
                if eDate = 0D then
                    eDate := WorkDate();

                if sDate > WorkDate() then
                    error('Start Date cannot be greater than work date.');

                if eDate < sDate then
                    error('End Date cannot be less than Start Date.');

                if (sDate = 0D) then
                    Error('Please enter Start Date.');

                TempSDate := sDate;

                for i := 1 to 6 do begin
                    if TempSDate > eDate then
                        break;

                    TempEDate := CalcDate('<30D>', TempSDate);
                    if TempEDate > eDate then
                        TempEDate := eDate;

                    DateFilter := Format(TempSDate) + '..' + Format(TempEDate);
                    DateDic.Add(i, DateFilter);
                    TempSDate := CalcDate('<1D>', TempEDate);
                end;

                //Date Range Calculation range 180-360
                if TempSDate > eDate then
                    exit;
                TempEDate := CalcDate('<180D>', TempSDate);
                if TempEDate > eDate then
                    TempEDate := eDate;
                DateFilter := Format(TempSDate) + '..' + Format(TempEDate);
                DateDic.Add(7, DateFilter);

                //Date Range Calculation range >360
                TempSDate := CalcDate('<1D>', TempEDate);
                if TempSDate > eDate then
                    exit;
                DateFilter := Format(TempSDate) + '..';
                DateDic.Add(8, DateFilter);
            end;
        
            trigger OnAfterGetRecord()
            var
                ILE: Record "Item Ledger Entry";
            begin
                ILE.SetFilter("Item No.", '%1', Item."No.");
                if (sDate <> 0D) and (eDate <> 0D) then 
                    ILE.SetFilter("Posting Date", '%1..%2', sDate, eDate)
                else if sDate <> 0D then
                    ILE.SetFilter("Posting Date", '%1..', sDate)
                else if eDate <> 0D then
                    ILE.SetFilter("Posting Date", '..%1', eDate);

                ILE.SetFilter("Batch No.", '<>%1', '');
                itemhide := false;
                if ILE.IsEmpty() then
                    itemhide := true;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                    field(sDate; sDate)
                    {
                        Caption = 'Start Date';
                        ToolTip = 'Start Date';
                        ApplicationArea = All;
                        ShowMandatory = true;
                    }
                    field(eDate; eDate)
                    {
                        Caption = 'End Date';
                        ToolTip = 'End Date';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    rendering
    {
        layout(BatchAnalysisLayout)
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Batch Analysis.rdl';
        }
    }

    var
        ReportTxt: Label 'Batch Analysis';
        sDate, eDate : date;
        itemhide: Boolean;
        linehide: Boolean;
        totalblankline: Integer;
        RowNo: Integer;
        QuantityList: array[9] of Decimal;
        ValueList: array[9] of Decimal;
        // BatchDict: Dictionary of [Text, Integer];
        BatchList: List of [Text];
        Batch: Text;
        DateDic: Dictionary of [Integer, Text];
}