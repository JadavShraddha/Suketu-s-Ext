report 50134 "Stock Movement"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Stock Movement Layout";

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            column(No_; "No.") { }
            column(Product; Description) { }
            column(Item_Reference_Number; "Item Reference Number") { }
            column(rowNumber; RowNo) { }
            column(ReportTxt; ReportTxt) { }
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName()) { }
            column(StartDate; StartDate) { }
            column(EndDate; EndDate) { }

            dataitem(Integer; Integer)
            {
                column(Code; Location_Code) { }
                column(Name; Loc_Name) { }
                column(OpeningBalQty; OpeningBalQty) { }
                column(OpeningBalValue; OpeningBalValue) { }
                column(RecQty; RecQty) { }
                column(SalesReturnQty;SalesReturnQty){}
                column(TransferInQty;TransferInQty){}
                column(RecValue; RecValue) { }
                column(SalesReturnValue;SalesReturnValue){}
                column(TransferInValue;TransferInValue){}
                column(IssuedQty; IssuedQty) { }
                column(GoodReturnQty;GoodReturnQty){}
                column(TransferOutQty;TransferOutQty){}
                column(IssuedValue; IssuedValue) { }
                column(GoodReturnValue;GoodReturnValue){}
                column(TransferOutValue;TransferOutValue){}
                column(BalanceQty; BalanceQty) { }
                column(BalanceValue; BalanceValue) { }
                column(AverageRate; AverageRate) { }

                trigger OnAfterGetRecord()
                begin
                    // RowNo += 1;

                    if Number = 1 then begin
                        Location_Code := '';
                        Loc_Name := '';
                        Location.FindSet();
                    end
                    else begin
                        Location_Code := Location.Code;
                        Loc_Name := Location.Name;
                        Location.Next();
                    end;

                    ClearVariables();
                    CalcOpenBalance(Item."No.", Location_Code);
                    CalcRecvBalance(Item."No.", Location_Code);
                    CalcIssuedBalance(Item."No.", Location_Code);
                    CalcEndingBalance();

                    if Not ((RecQty = 0) and (SalesReturnQty = 0) and (TransferInQty = 0) and (IssuedQty = 0) and (SalesReturnQty = 0) and (TransferOutQty = 0) and (BalanceQty = 0)) then
                        RowNo += 1;

                    //Calculate Opening Balance
                    // ItemLedgerEntry.SetRange("Item No.", Item."No.");
                    // ItemLedgerEntry.SetRange("Posting Date", 0D, StartDate - 1);
                    // ItemLedgerEntry.SetFilter("Location Code", Code);
                    // if ItemLedgerEntry.FindSet() then
                    //     repeat
                    //         ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                    //         ItemLedgerEntry.CalcFields("Cost Amount (Expected)");
                    //         OpeningBalQty += ItemLedgerEntry.Quantity;
                    //         OpeningBalValue += ItemLedgerEntry."Cost Amount (Actual)";
                    //         OpeningBalValue += ItemLedgerEntry."Cost Amount (Expected)";
                    //     until ItemLedgerEntry.Next() = 0;

                    //Calculate Received Quantity and Stock Value
                    // Clear(ItemLedgerEntry);
                    // ItemLedgerEntry.SetRange("Item No.", Item."No.");
                    // ItemLedgerEntry.SetFilter("Location Code", Code);
                    // ItemLedgerEntry.SetFilter("Entry Type", '%1|%2', ItemLedgerEntry."Entry Type"::Purchase, ItemLedgerEntry."Entry Type"::Sale);
                    // ItemLedgerEntry.SetFilter("Document Type", '%1|%2|%3', ItemLedgerEntry."Document Type"::"Purchase Receipt", ItemLedgerEntry."Document Type"::"Purchase Credit Memo", ItemLedgerEntry."Document Type"::"Sales Return Receipt", ItemLedgerEntry."Document Type"::"Transfer Receipt", ItemLedgerEntry."Document Type"::"Inventory Receipt");
                    // ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
                    // if ItemLedgerEntry.FindSet() then
                    //     repeat
                    //         ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                    //         ItemLedgerEntry.CalcFields("Cost Amount (Expected)");

                    //         RecQty += ItemLedgerEntry.Quantity;
                    //         RecValue += ItemLedgerEntry."Cost Amount (Actual)";
                    //         RecValue += ItemLedgerEntry."Cost Amount (Expected)";
                    //     until ItemLedgerEntry.Next() = 0;

                    //Calculate Issued Quantity and Stock Value
                    // Clear(ItemLedgerEntry);
                    // ItemLedgerEntry.SetRange("Item No.", Item."No.");
                    // ItemLedgerEntry.SetFilter("Location Code", Code);
                    // ItemLedgerEntry.SetFilter("Entry Type", '%1|%2', ItemLedgerEntry."Entry Type"::Purchase, ItemLedgerEntry."Entry Type"::Sale);
                    // ItemLedgerEntry.SetFilter("Document Type", '%1|%2|%3', ItemLedgerEntry."Document Type"::"Sales Shipment", ItemLedgerEntry."Document Type"::"Sales Credit Memo", ItemLedgerEntry."Document Type"::"Purchase Return Shipment", ItemLedgerEntry."Document Type"::"Transfer Shipment", ItemLedgerEntry."Document Type"::"Inventory Shipment");
                    // ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
                    // if ItemLedgerEntry.FindSet() then
                    //     repeat
                    //         ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                    //         ItemLedgerEntry.CalcFields("Cost Amount (Expected)");

                    //         IssuedQty += ItemLedgerEntry.Quantity;
                    //         IssuedValue += ItemLedgerEntry."Cost Amount (Actual)";
                    //         IssuedValue += ItemLedgerEntry."Cost Amount (Expected)";
                    //     until ItemLedgerEntry.Next() = 0;

                    //Calculate Balance Quantity and Value
                    // BalanceQty := OpeningBalQty + RecQty + IssuedQty;
                    // BalanceValue := OpeningBalValue + RecValue + IssuedValue;
                    // if BalanceQty <> 0 then
                    //     AverageRate := BalanceValue / BalanceQty;
                end;

                trigger OnPreDataItem()
                var
                begin
                    Clear(Location);
                    if Location.FindSet() then
                        TotalLocation := Location.Count() + 1;

                    Integer.SetRange(Number, 1, TotalLocation);
                end;
            }

            trigger OnPreDataItem()
            begin
                RowNo := 0;

                if startDate.ToText() = '' then
                    Error('Please Enter Starting Date');
                if endDate.ToText() = '' then
                    endDate := Today();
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
                    field(Start_Date; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Enter the start date for the stock ledger report.';
                        ShowMandatory = true;
                    }
                    field(End_Date; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Enter the end date for the stock ledger report.';
                        ShowMandatory = true;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Stock Movement Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock Movement.rdl';
        }
    }

    var
        Location: Record Location;
        Location_Code: Code[10];
        Loc_Name: Text[100];
        startDate: Date;
        endDate: Date;
        OpeningBalQty: Integer;
        OpeningBalValue: Decimal;
        RecQty: Integer;
        SalesReturnQty: Integer;
        TransferInQty: Integer;
        RecValue: Decimal;
        SalesReturnValue: Decimal;
        TransferInValue: Decimal;

        IssuedQty: Integer;
        GoodReturnQty: Integer;
        TransferOutQty: Integer;
        
        IssuedValue: Decimal;
        GoodReturnValue: Decimal;
        TransferOutValue: Decimal;
        BalanceQty: Integer;
        BalanceValue: Decimal;
        AverageRate: Decimal;
        RowNo: Integer;
        ReportTxt: Label 'Stock Movement';
        TotalLocation: Integer;

    local procedure ClearVariables()
    begin
        Clear(OpeningBalQty);
        Clear(OpeningBalValue);
        Clear(RecQty);
        Clear(SalesReturnQty);
        Clear(TransferInQty);
        Clear(RecValue);
        Clear(SalesReturnValue);
        Clear(TransferInValue);
        Clear(IssuedQty);
        Clear(GoodReturnQty);
        Clear(TransferOutQty);
        Clear(IssuedValue);
        Clear(GoodReturnValue);
        Clear(TransferOutValue);
        Clear(BalanceQty);
        Clear(BalanceValue);
        Clear(AverageRate);
    end;

    local procedure CalcOpenBalance(ItemNo: Code[20]; LocationCode: Code[10])
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetRange("Posting Date", 0D, StartDate - 1);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                OpeningBalQty += ItemLedgerEntry.Quantity;
                OpeningBalValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;
    end;

    local procedure CalcRecvBalance(ItemNo: Code[20]; LocationCode: Code[10])
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);

        //GR
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        ItemLedgerEntry.SetFilter("Entry Type", '%1', ItemLedgerEntry."Entry Type"::Purchase);
        ItemLedgerEntry.SetFilter("Document Type", '%1|%2|%3', ItemLedgerEntry."Document Type"::"Purchase Receipt", ItemLedgerEntry."Document Type"::"Inventory Receipt", ItemLedgerEntry."Document Type"::" ");
        ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                RecQty += ItemLedgerEntry.Quantity;
                RecValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;

        //Sales Return
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        ItemLedgerEntry.SetFilter("Entry Type", '%1', ItemLedgerEntry."Entry Type"::Sale);
        ItemLedgerEntry.SetFilter("Document Type", '%1|%2', ItemLedgerEntry."Document Type"::"Sales Credit Memo", ItemLedgerEntry."Document Type"::"Sales Return Receipt");
        ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                SalesReturnQty += ItemLedgerEntry.Quantity;
                SalesReturnValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;

        //Transfer In
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        ItemLedgerEntry.SetFilter("Entry Type", '%1|%2', ItemLedgerEntry."Entry Type"::Transfer, ItemLedgerEntry."Entry Type"::"Positive Adjmt.");
        ItemLedgerEntry.SetFilter("Document Type", '%1|%2', ItemLedgerEntry."Document Type"::"Transfer Receipt", ItemLedgerEntry."Document Type"::" ");
        ItemLedgerEntry.SetFilter(Quantity, '>%1', 0);
        ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                TransferInQty += ItemLedgerEntry.Quantity;
                TransferInValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;
    end;

    local procedure CalcIssuedBalance(ItemNo: Code[20]; LocationCode: Code[10])
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        //sales
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        ItemLedgerEntry.SetFilter("Entry Type", '%1', ItemLedgerEntry."Entry Type"::Sale);
        ItemLedgerEntry.SetFilter("Document Type", '%1|%2|%3', ItemLedgerEntry."Document Type"::"Sales Shipment", ItemLedgerEntry."Document Type"::"Inventory Shipment", ItemLedgerEntry."Document Type"::" ");
        ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                IssuedQty += ItemLedgerEntry.Quantity;
                IssuedValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;


        //Goods Return
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        ItemLedgerEntry.SetFilter("Entry Type", '%1', ItemLedgerEntry."Entry Type"::Purchase);
        ItemLedgerEntry.SetFilter("Document Type", '%1|%2', ItemLedgerEntry."Document Type"::"Purchase Credit Memo", ItemLedgerEntry."Document Type"::"Purchase Return Shipment");
        ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                GoodReturnQty += ItemLedgerEntry.Quantity;
                GoodReturnValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;

        //Transfer Out
        Clear(ItemLedgerEntry);
        ItemLedgerEntry.SetRange("Item No.", ItemNo);
        ItemLedgerEntry.SetFilter("Location Code", '=%1', LocationCode);
        ItemLedgerEntry.SetFilter("Entry Type", '%1|%2', ItemLedgerEntry."Entry Type"::Transfer, ItemLedgerEntry."Entry Type"::"Negative Adjmt.");
        ItemLedgerEntry.SetFilter("Document Type", '%1|%2', ItemLedgerEntry."Document Type"::"Transfer Shipment", ItemLedgerEntry."Document Type"::" ");
        ItemLedgerEntry.SetFilter(Quantity, '<0');
        ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
        if ItemLedgerEntry.FindSet() then
            repeat
                ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                TransferOutQty += ItemLedgerEntry.Quantity;
                TransferOutValue += ItemLedgerEntry."Cost Amount (Actual)";
            until ItemLedgerEntry.Next() = 0;
    end;

    local procedure CalcEndingBalance()
    begin
        BalanceQty := OpeningBalQty + RecQty + SalesReturnQty + TransferInQty + IssuedQty + GoodReturnQty + TransferOutQty;
        BalanceValue := OpeningBalValue + RecValue + SalesReturnValue + TransferInValue + IssuedValue + GoodReturnValue + TransferOutValue;
        if BalanceQty <> 0 then
            AverageRate := BalanceValue / BalanceQty;
    end;
}