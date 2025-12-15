report 50132 "Stock Sales & Receipt"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Stock Sales & Receipt Layout";

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            column(No_; "No.") { }
            column(Product; Description) { }
            column(Item_Reference_Number; "Item Reference Number") { }
            column(OpeningBalQty; OpeningBalQty) { }
            column(OpeningBalValue; OpeningBalValue) { }
            column(RecQty; RecQty) { }
            column(RecValue; RecValue) { }
            column(IssuedQty; IssuedQty) { }
            column(IssuedValue; IssuedValue) { }
            column(BalanceQty; BalanceQty) { }
            column(BalanceValue; BalanceValue) { }
            column(AverageRate; AverageRate) { }
            column(rowNumber; RowNo) { }
            column(ReportTxt; ReportTxt) { }
            column(COMPANYNAME; COMPANYPROPERTY.DisplayName()) { }
            column(StartDate; StartDate) { }
            column(EndDate; EndDate) { }

            trigger OnAfterGetRecord()
            var
                ValueEntry: Record "Value Entry";
                ItemLedgerEntry: Record "Item Ledger Entry";
            begin
                RowNo += 1;

                ClearVariables();
                Clear(ItemLedgerEntry);
                Clear(ValueEntry);

                //Calculate Opening Balance
                ItemLedgerEntry.SetRange("Item No.", "No.");
                ItemLedgerEntry.SetRange("Posting Date", 0D, StartDate - 1);
                if LocationFilter <> '' then
                    ItemLedgerEntry.SetFilter("Location Code", LocationFilter);
                if ItemLedgerEntry.FindSet() then
                    repeat
                        ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                        ItemLedgerEntry.CalcFields("Cost Amount (Expected)");
                        OpeningBalQty += ItemLedgerEntry.Quantity;
                        OpeningBalValue += ItemLedgerEntry."Cost Amount (Actual)";
                        OpeningBalValue += ItemLedgerEntry."Cost Amount (Expected)";
                    until ItemLedgerEntry.Next() = 0;

                //Calculate Received Quantity and Stock Value
                Clear(ItemLedgerEntry);
                ItemLedgerEntry.SetRange("Item No.", "No.");
                ItemLedgerEntry.SetFilter("Entry Type", '%1|%2', ItemLedgerEntry."Entry Type"::Purchase, ItemLedgerEntry."Entry Type"::Sale);
                ItemLedgerEntry.SetFilter("Document Type", '%1|%2|%3', ItemLedgerEntry."Document Type"::"Purchase Receipt", ItemLedgerEntry."Document Type"::"Purchase Credit Memo", ItemLedgerEntry."Document Type"::"Sales Return Receipt");
                if LocationFilter <> '' then
                    ItemLedgerEntry.SetFilter("Location Code", LocationFilter);
                ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
                if ItemLedgerEntry.FindSet() then
                    repeat
                        ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                        ItemLedgerEntry.CalcFields("Cost Amount (Expected)");

                        RecQty += ItemLedgerEntry.Quantity;
                        RecValue += ItemLedgerEntry."Cost Amount (Actual)";
                        RecValue += ItemLedgerEntry."Cost Amount (Expected)";
                    until ItemLedgerEntry.Next() = 0;

                //Calculate Issued Quantity and Stock Value
                Clear(ItemLedgerEntry);
                ItemLedgerEntry.SetRange("Item No.", "No.");
                ItemLedgerEntry.SetFilter("Entry Type", '%1|%2', ItemLedgerEntry."Entry Type"::Purchase, ItemLedgerEntry."Entry Type"::Sale);
                ItemLedgerEntry.SetFilter("Document Type", '%1|%2|%3', ItemLedgerEntry."Document Type"::"Sales Shipment", ItemLedgerEntry."Document Type"::"Sales Credit Memo", ItemLedgerEntry."Document Type"::"Purchase Return Shipment");
                if LocationFilter <> '' then
                    ItemLedgerEntry.SetFilter("Location Code", LocationFilter);
                ItemLedgerEntry.SetRange("Posting Date", StartDate, EndDate);
                if ItemLedgerEntry.FindSet() then
                    repeat
                        ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                        ItemLedgerEntry.CalcFields("Cost Amount (Expected)");

                        IssuedQty += ItemLedgerEntry.Quantity;
                        IssuedValue += ItemLedgerEntry."Cost Amount (Actual)";
                        IssuedValue += ItemLedgerEntry."Cost Amount (Expected)";
                    until ItemLedgerEntry.Next() = 0;

                //Calculate Balance Quantity and Value
                BalanceQty := OpeningBalQty + RecQty + IssuedQty;
                BalanceValue := OpeningBalValue + RecValue + IssuedValue;
                if BalanceQty <> 0 then
                    AverageRate := BalanceValue / BalanceQty;
            end;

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
                    field(Location_Filter; LocationFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Location';
                        ToolTip = 'Enter the location filter for the stock ledger report.';
                        TableRelation = Location.Code;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Stock Sales & Receipt Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock Sales & Receipt.rdl';
        }
    }

    var
        startDate: Date;
        endDate: Date;
        OpeningBalQty: Integer;
        OpeningBalValue: Decimal;
        RecQty: Integer;
        RecValue: Decimal;
        IssuedQty: Integer;
        IssuedValue: Decimal;
        BalanceQty: Integer;
        BalanceValue: Decimal;
        AverageRate: Decimal;
        RowNo: Integer;
        ReportTxt: Label 'Stock Sales & Receipt';
        LocationFilter: Text;

    local procedure ClearVariables()
    begin
        Clear(OpeningBalQty);
        Clear(OpeningBalValue);
        Clear(RecQty);
        Clear(RecValue);
        Clear(IssuedQty);
        Clear(IssuedValue);
        Clear(BalanceQty);
        Clear(BalanceValue);
        Clear(AverageRate);
    end;
}