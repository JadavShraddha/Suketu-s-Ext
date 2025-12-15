report 50138 Profitability
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Profitability Report';
    DefaultRenderingLayout = Profitability;
    
    dataset
    {
        dataitem(Integer;Integer)
        {
            column(Number;Number){}
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(Created_User_; UserId) { }
           
            column(StartDate;StartDate){}
            column(EndDate;EndDate){}
            column(DateFilter;DateFilter){}
            column(ItemFilter;ItemFilter){}
            column(ItemCategoryFilter;ItemCategoryFilter){}
            column(CustomerFilter;CustomerFilter){}
            column(InvoiceFilter;InvoiceFilter){}
            column(GroupNo;GroupNo){}
            column(GroupName;GroupName){}
            column(IsShow; IsShow) { }

            dataitem(ValueEntryLoop;Integer)
            {
                column(Name; Name[ValueEntryLoop.Number]) { }
                column(TotalList;TotalList[ValueEntryLoop.Number]){}
                column(RowNo; RowNo) { }
                column(Value_Number; ValueEntryLoop.Number){}

                trigger OnAfterGetRecord()
                begin
                    RowNo += 1 ;
                end;

                trigger OnPreDataItem() 
                begin
                    ValueEntryLoop.SetRange(Number, 1, 5);
                    RowNo := 0;
                end;
            }

            trigger OnAfterGetRecord()
            var
                ValueEntry: Record "Value Entry";
                CustomItemFilter: Text;
                TempItem: Record Item;
                i: Integer;
            begin
                Clear(TotalList);

                if DateFilter <> '..' then
                    ValueEntry.SetFilter("Posting Date", DateFilter);
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Source Type", ValueEntry."Source Type"::Customer);

                case GroupBy of
                    GroupBy::Product:
                        begin
                            if Number = 1 then
                                Item.FindSet()
                            else
                                Item.Next();

                            Clear(GroupNo);
                            Clear(GroupName);
                            GroupNo := Item."No.";
                            GroupName := Item.Description;

                            ValueEntry.SetFilter("Item No.", Item."No.");;

                            if CustomerFilter <> '' then
                                ValueEntry.SetFilter("Source No.", CustomerFilter);

                            if InvoiceFilter <> '' then begin
                                ValueEntry.SetFilter("Document Type", Format(ValueEntry."Document Type"::"Sales Invoice"));
                                ValueEntry.SetFilter("Document No.", InvoiceFilter);
                            end;

                            //calculate profit
                            if valueEntry.FindSet() then
                            repeat
                                TotalList[1] += valueEntry."Sales Amount (Actual)";
                                TotalList[2] += ValueEntry."Cost Amount (Actual)";
                            until ValueEntry.Next() = 0;

                            TotalList[4] := TotalList[1] + TotalList[2];
                            if TotalList[1] <> 0 then
                                TotalList[5] := (TotalList[4] * 100) / TotalList[1];
                               
                        end;

                    GroupBy::"Product Group":
                        begin
                            if Number = 1 then
                                ItemGroup.FindSet()
                            else
                                ItemGroup.Next();

                            Clear(GroupNo);
                            Clear(GroupName);
                            GroupNo := ItemGroup.Code;
                            GroupName := ItemGroup.Description;

                            if ItemFilter <> '' then
                                ValueEntry.SetFilter("Item No.", ItemFilter);

                            TempItem.SetFilter("Item Category Code", ItemGroup.Code);
                            if TempItem.FindSet() then
                                CustomItemFilter:= TempItem.GetFilter("No.");

                            if CustomItemFilter <> '' then
                                ValueEntry.SetFilter("Item No.", '%1&%2', ItemFilter, CustomItemFilter);

                            if CustomerFilter <> '' then
                                ValueEntry.SetFilter("Source No.", CustomerFilter);

                            if InvoiceFilter <> '' then begin
                                ValueEntry.SetFilter("Document Type", Format(ValueEntry."Document Type"::"Sales Invoice"));
                                ValueEntry.SetFilter("Document No.", InvoiceFilter);
                            end;

                            //calculate profit
                            if valueEntry.FindSet() then
                                repeat
                                    TotalList[1] += valueEntry."Sales Amount (Actual)";
                                    TotalList[2] += ValueEntry."Cost Amount (Actual)";
                                until ValueEntry.Next() = 0;

                            TotalList[4] := TotalList[1] + TotalList[2];
                            if TotalList[1] <> 0 then
                                TotalList[5] := (TotalList[4] * 100) / TotalList[1];

                        end;

                    GroupBy::Customer:
                        begin
                            if Number = 1 then
                                Customer.FindSet()
                            else
                                Customer.Next();

                            Clear(GroupNo);
                            Clear(GroupName);
                            GroupNo := Customer."No.";
                            GroupName := Customer.Name;

                            ValueEntry.SetRange("Source Type", ValueEntry."Source Type"::Customer);
                            ValueEntry.SetFilter("Source No.", Customer."No.");

                            if ItemFilter <> '' then
                                ValueEntry.SetFilter("Item No.", ItemFilter);

                            if ItemCategoryFilter <> '' then begin
                                TempItem.SetFilter("Item Category Code", ItemCategoryFilter);
                                CustomItemFilter := TempItem.GetFilter("No.");
                                ValueEntry.SetFilter("Item No.", '%1&%2', ItemFilter, CustomItemFilter);
                            end;

                            if InvoiceFilter <> '' then begin
                                ValueEntry.SetFilter("Document Type", Format(ValueEntry."Document Type"::"Sales Invoice"));
                                ValueEntry.SetFilter("Document No.", InvoiceFilter);
                            end;

                            //calculate profit
                            if valueEntry.FindSet() then
                                repeat
                                    TotalList[1] += valueEntry."Sales Amount (Actual)";
                                    TotalList[2] += ValueEntry."Cost Amount (Actual)";
                                until ValueEntry.Next() = 0;

                            TotalList[4] := TotalList[1] + TotalList[2];
                            if TotalList[1] <> 0 then
                                TotalList[5] := (TotalList[4] * 100) / TotalList[1];

                        end;

                    GroupBy::Invoice:
                        begin
                            if Number = 1 then
                                SalesInvoice.FindSet()
                            else
                                SalesInvoice.Next();

                            Clear(GroupNo);
                            Clear(GroupName);
                            GroupNo := SalesInvoice."No.";
                            GroupName := SalesInvoice."Sell-to Customer Name";

                            ValueEntry.SetFilter("Document Type", Format(ValueEntry."Document Type"::"Sales Invoice"));
                            ValueEntry.SetFilter("Document No.", SalesInvoice."No.");

                            if ItemFilter <> '' then
                                ValueEntry.SetFilter("Item No.", ItemFilter);

                            if ItemCategoryFilter <> '' then begin
                                TempItem.SetFilter("Item Category Code", ItemCategoryFilter);
                                CustomItemFilter := TempItem.GetFilter("No.");
                                ValueEntry.SetFilter("Item No.", '%1&%2', ItemFilter, CustomItemFilter);
                            end;

                            if CustomerFilter <> '' then
                                ValueEntry.SetFilter("Source No.", CustomerFilter);

                            //calculate profit
                            if valueEntry.FindSet() then
                                repeat
                                    TotalList[1] += valueEntry."Sales Amount (Actual)";
                                    TotalList[2] += ValueEntry."Cost Amount (Actual)";
                                until ValueEntry.Next() = 0;

                            TotalList[4] := TotalList[1] + TotalList[2];
                            if TotalList[1] <> 0 then
                                TotalList[5] := (TotalList[4] * 100) / TotalList[1];

                        end;
                end;

                //determine Show or not
                IsShow := false;
                for i := 1 to 5 do
                    if TotalList[i] <> 0 then begin
                        IsShow := true;
                        break;
                    end;
            end;

            trigger OnPreDataItem()
            begin
                case GroupBy of
                    GroupBy::Product:
                        begin
                            if ItemFilter <> '' then
                                Item.SetFilter("No.", ItemFilter);
                            if ItemCategoryFilter <> '' then
                                Item.SetFilter("Item Category Code", ItemCategoryFilter);

                            if Item.FindSet() then
                                LoopCount := Item.Count();
                        end;

                    GroupBy::"Product Group":
                        begin
                            if ItemCategoryFilter <> '' then
                              ItemGroup.SetFilter(Code, ItemCategoryFilter); 

                            if ItemGroup.FindSet() then
                                LoopCount := ItemGroup.Count;
                        end;     

                    GroupBy::Customer:
                        begin
                           if CustomerFilter <> '' then
                                Customer.SetFilter("No.", CustomerFilter);

                           if Customer.FindSet() then
                               LoopCount := Customer.Count;
                        end;

                    GroupBy::Invoice:
                        begin
                            if InvoiceFilter <> '' then
                                SalesInvoice.SetFilter("No.", InvoiceFilter);

                            if SalesInvoice.FindSet() then
                                LoopCount := SalesInvoice.Count;
                        end;
                end;

                Integer.SetRange(Number, 1, LoopCount); 
                DateFilter := Format(StartDate) + '..' + Format(EndDate);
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
                group(Options)
                {
                    field(StartDate;StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the start date for the report.';
                    }
                    field(EndDate;EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for the report.';
                    }
                    field(GroupBy;GroupBy)
                    {
                        ApplicationArea = All;
                        Caption = 'Group By';
                        ToolTip = 'Specifies how to group the report data.';
                    }
                    field(ItemFilter;ItemFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Item';
                        ToolTip = 'Specifies a filter for items.';
                        TableRelation = Item."No.";
                    }
                    field(ItemCategoryFilter;ItemCategoryFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Category';
                        ToolTip = 'Specifies a filter for item categories.';
                        TableRelation = "Item Category"."Code";
                    }
                    field(CustomerFilter;CustomerFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Customer';
                        ToolTip = 'Specifies a filter for customers.';
                        TableRelation = Customer."No.";
                    }
                    field(InvoiceFilter;InvoiceFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Invoice';
                        ToolTip = 'Specifies a filter for invoices.';
                        TableRelation = "Sales Invoice Header"."No.";
                    }
                }
            }
        }
    }
    
    rendering
    {
        layout(Profitability)
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Profitability2.rdl';
        }
    }

    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
    begin
        Name[1] := 'Sales';
        Name[2] := 'COGS';
        Name[3] := 'Non-Invtbl Costs';
        Name[4] := 'Profit';
        Name[5] := 'Profit %';

        //change the item category filter to include child categories
        if ItemCategoryFilter <> '' then
            ItemCategoryFilter := ReportHandler.CreateItemCategoryFilter(ItemCategoryFilter).Substring(2);
    end;

    var
        RowNo: Integer;
        StartDate: Date;
        EndDate: Date;
        DateFilter: Text;
        GroupBy: Option Product, "Product Group", Customer, Invoice;
        ItemFilter: Text;
        ItemCategoryFilter: Text;
        CustomerFilter: Text;
        InvoiceFilter: Text;

        Item: Record Item;
        ItemGroup: Record "Item Category";
        Customer: Record Customer;
        SalesInvoice: Record "Sales Invoice Header";

        LoopCount: Integer;
        GroupNo: Code[50];
        GroupName: Text[100];
        Name: array[5] of Text[50];
        TotalList: array[5] of Decimal;
        IsShow: Boolean;

    // local procedure CalculateProfit(valueEntry: Record "Value Entry")
    // begin
    //     if valueEntry.FindSet() then
    //     repeat
    //         TotalList[1] += valueEntry."Sales Amount (Actual)";
    //         TotalList[2] += ValueEntry."Cost Amount (Actual)";
    //     until ValueEntry.Next() = 0;

    //     TotalList[4] := TotalList[1] - TotalList[2];
    //     if TotalList[1] <> 0 then
    //         TotalList[5] := ( TotalList[4] * 100 ) / TotalList[1];
    // end;
}

// report 50138 "Profitability Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Profitability.rdl";
//     Caption = 'Profitability Report';

//     dataset
//     {
//         dataitem(Item; Item)
//         {
//             RequestFilterFields = "No.", "Item Category Code";
//             column(No_; "No.") { }
//             column(Description; Description) { }
//             column(Item_Group; "Item Category Code") { }
//             column(ReportTxt; ReportTxt) { }
//             column(RowNo; RowNo) { }
//             column(SDate; SDate) { }
//             column(EDate; EDate) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(Created_User_; UserId) { }

//             dataitem(ValueEntryLoop; Integer)
//             {
//                 DataItemTableView = sorting(Number);
//                 dataitem("Value Entry"; "Value Entry")
//                 {
//                     DataItemLinkReference = Item;
//                     dataitemlink = "Item No." = field("No.");
//                     RequestFilterFields = "Source No.", "Document Type", "Document No.", "Posting Date";
//                     // DataItemTableView = where("Source Type" = const(Customer), "Document Type" = filter(= "Sales Invoice" | "Sales Shipment" | "Sales Credit Memo" | "Sales Return Receipt"));
//                     DataItemTableView = where("Source Type" = const(Customer), "Document Type" = filter("Sales Invoice" | "Sales Shipment" | "Sales Credit Memo" | "Sales Return Receipt"));

//                     column(Entry_No_; "Entry No.") { }
//                     column(Source_No_; "Source No.") { }
//                     column(SourceName; SourceName) { }

//                     trigger OnAfterGetRecord()
//                     var
//                         Customer: Record Customer;
//                         ILE: Record "Item Ledger Entry";
//                         ILE2: Record "Item Ledger Entry";
//                         VE: Record "Value Entry";
//                         AdjustCost: List of [text];
//                     begin
//                         Clear(SourceName);
//                         if "Value Entry"."Source Type" = "Value Entry"."Source Type"::Customer then
//                             if Customer.Get("Value Entry"."Source No.") then
//                                 SourceName := Customer.Name;

//                         TempSales += "Value Entry"."Sales Amount (Actual)";

//                         if ValueEntryLoop.Number = 2 then begin
//                             // VE.SetFilter("Posting Date", DateFilter);
//                             // VE.SetRange("Item No.", "Value Entry"."Item No.");
//                             // VE.SetRange(Adjustment, true);
//                             // VE.SetRange("Item Ledger Entry Type", "Value Entry"."Item Ledger Entry Type"::Sale);
//                             // VE.SetRange("Document No.", "Value Entry"."Document No.");
//                             // if VE.findset then begin
//                             // TempCOGS := 0;
//                             // repeat
//                             //     if not AdjustCost.Contains(VE."Return Reason Code") then
//                             //         AdjustCost.Add(VE."Return Reason Code");
//                             // until VE.Next() = 0;
//                             // else begin
//                             ILE2.Reset();
//                             ILE2.SetRange("Entry No.", "Value Entry"."Item Ledger Entry No.");
//                             if ILE2.FindFirst() then begin
//                                 ILE.SetFilter("Item No.", ILE2."Item No.");
//                                 ILE.SetFilter("Posting Date", DateFilter);
//                                 ILE.SetRange("Entry Type", ILE."Entry Type"::Purchase);
//                                 ILE.SetRange("Document Type", ILE."Document Type"::"Purchase Receipt");
//                                 if ILE2."Serial No." <> '' then begin
//                                     ILE.SetRange("Serial No.", ILE2."Serial No.");
//                                     IF ILE.FindFirst() then
//                                         TempCOGS -= (ILE."Expected Cost of Custom Duty" + ILE."Expected Cost of Brokerage" + ILE."Expected Cost" + ILE."Other Charges");

//                                 end
//                                 else
//                                     if ILE.FindFirst() then
//                                         TempCOGS -= ((ILE."Expected Cost of Custom Duty" + ILE."Expected Cost of Brokerage" + ILE."Expected Cost" + ILE."Other Charges") / ILE.Quantity);

//                             end;
//                             // end;
//                         end
//                         else
//                             TempCOGS += "Value Entry"."Cost Amount (Actual)";
//                     end;

//                     trigger OnPreDataItem()
//                     var
//                         VE: Record "Value Entry";
//                     begin

//                         "Value Entry".SetFilter("Posting Date", DateFilter);
//                         "Value Entry".SetRange("Item Ledger Entry Type", "Value Entry"."Item Ledger Entry Type"::Sale);

//                         case ValueEntryLoop.Number of
//                             1:
//                                 "Value Entry".SetRange(Adjustment, false);

//                             2:
//                                 begin
//                                     "Value Entry".SetRange("Document Type", "Value Entry"."Document Type"::"Sales Invoice");
//                                     "Value Entry".SetRange(Adjustment, false);
//                                 end;

//                             3:
//                                 begin
//                                     "Value Entry".SetRange(Adjustment, true);
//                                     "Value Entry".SetRange("Return Reason Code", 'FC');
//                                 end;

//                             4:
//                                 begin
//                                     "Value Entry".SetRange(Adjustment, true);
//                                     "Value Entry".SetRange("Return Reason Code", 'CD');
//                                 end;
//                             5:
//                                 begin
//                                     "Value Entry".SetRange(Adjustment, true);
//                                     "Value Entry".SetRange("Return Reason Code", 'BR');
//                                 end;
//                             6:
//                                 begin
//                                     "Value Entry".SetRange(Adjustment, true);
//                                     "Value Entry".SetRange("Return Reason Code", 'OTHER');
//                                 end;
//                         end;
//                     end;

//                     trigger OnPostDataItem()
//                     begin
//                         TempProfit := TempSales + TempCOGS + TempNonInvtblCosts;
//                         if TempSales <> 0 then
//                             TempProfitPer := TempProfit / TempSales * 100;

//                         case ValueEntryLoop.Number of
//                             1:
//                                 begin
//                                     SalesWithoutCharge[1] := TempSales;
//                                     SalesWithoutCharge[2] := TempCOGS;
//                                     SalesWithoutCharge[3] := TempNonInvtblCosts;
//                                     SalesWithoutCharge[4] := TempProfit;
//                                     SalesWithoutCharge[5] := TempProfitPer;
//                                 end;
//                             2:
//                                 begin
//                                     ExpectedCost[1] := 0;
//                                     ExpectedCost[2] := TempCOGS;
//                                     ExpectedCost[3] := 0;
//                                     ExpectedCost[4] := TempCOGS;
//                                     ExpectedCost[5] := 0;
//                                 end;
//                             3:
//                                 begin
//                                     OnlyFC[1] := TempSales;
//                                     OnlyFC[2] := TempCOGS;
//                                     OnlyFC[3] := TempNonInvtblCosts;
//                                     OnlyFC[4] := TempProfit;
//                                     OnlyFC[5] := TempProfitPer;
//                                 end;
//                             4:
//                                 begin
//                                     OnlyCD[1] := TempSales;
//                                     OnlyCD[2] := TempCOGS;
//                                     OnlyCD[3] := TempNonInvtblCosts;
//                                     OnlyCD[4] := TempProfit;
//                                     OnlyCD[5] := TempProfitPer;
//                                 end;
//                             5:
//                                 begin
//                                     OnlyBR[1] := TempSales;
//                                     OnlyBR[2] := TempCOGS;
//                                     OnlyBR[3] := TempNonInvtblCosts;
//                                     OnlyBR[4] := TempProfit;
//                                     OnlyBR[5] := TempProfitPer;
//                                 end;
//                             6:
//                                 begin
//                                     OnlyOther[1] := TempSales;
//                                     OnlyOther[2] := TempCOGS;
//                                     OnlyOther[3] := TempNonInvtblCosts;
//                                     OnlyOther[4] := TempProfit;
//                                     OnlyOther[5] := TempProfitPer;
//                                 end;

//                         end;
//                         Clear(TempSales);
//                         Clear(TempCOGS);
//                         Clear(TempNonInvtblCosts);
//                         Clear(TempProfit);
//                         Clear(TempProfitPer);
//                     end;
//                 }
//                 trigger OnPreDataItem()
//                 begin
//                     ValueEntryLoop.SetRange(Number, 1, 6);
//                 end;
//             }
//             dataitem(Integer; Integer)
//             {
//                 DataItemTableView = sorting(Number);
//                 column(Name; Name[Number]) { }
//                 column(SalesWithoutCharge; SalesWithoutCharge[Number]) { }
//                 column(OnlyCD; OnlyCD[Number]) { }
//                 column(OnlyFC; OnlyFC[Number]) { }
//                 column(OnlyBR; OnlyBR[Number]) { }
//                 column(OnlyOther; OnlyOther[Number]) { }
//                 column(ExpectedCost; ExpectedCost[Number]) { }
//                 column(NetSales; NetSales[Number]) { }
//                 column(TotalExpectedCost; TotalExpectedCost[Number]) { }
//                 column(Number; Number) { }
//                 column(ItemShow; ItemShow) { }

//                 trigger OnPreDataItem()
//                 begin
//                     Integer.SetRange(Number, 1, 5);

//                     NetSales[1] := SalesWithoutCharge[1] + OnlyCD[1] + OnlyFC[1] + OnlyBR[1] + OnlyOther[1];
//                     NetSales[2] := SalesWithoutCharge[2] + OnlyCD[2] + OnlyFC[2] + OnlyBR[2] + OnlyOther[2];
//                     NetSales[3] := SalesWithoutCharge[3] + OnlyCD[3] + OnlyFC[3] + OnlyBR[3] + OnlyOther[3];
//                     NetSales[4] := SalesWithoutCharge[4] + OnlyCD[4] + OnlyFC[4] + OnlyBR[4] + OnlyOther[4];
//                     if NetSales[1] <> 0 then
//                         NetSales[5] := NetSales[4] / NetSales[1] * 100
//                     else
//                         NetSales[5] := 0;

//                     TotalExpectedCost[1] := SalesWithoutCharge[1] + ExpectedCost[1];
//                     TotalExpectedCost[2] := SalesWithoutCharge[2] + ExpectedCost[2];
//                     TotalExpectedCost[3] := SalesWithoutCharge[3] + ExpectedCost[3];
//                     TotalExpectedCost[4] := SalesWithoutCharge[4] + ExpectedCost[4];
//                     if TotalExpectedCost[1] <> 0 then
//                         TotalExpectedCost[5] := TotalExpectedCost[4] / TotalExpectedCost[1] * 100
//                     else
//                         TotalExpectedCost[5] := 0;
//                 end;

//                 trigger OnAfterGetRecord()
//                 var
//                     i: Integer;
//                 begin
//                     Clear(Total);

//                     if Number = 5 then begin
//                         for i := 1 to 5 do
//                             Total += NetSales[i];

//                         ItemShow := true;
//                         if Total = 0 then
//                             ItemShow := false;
//                     end;
//                 end;
//             }

//             trigger OnPreDataItem()
//             begin
//                 Clear(OnlyBR);
//                 Clear(OnlyOther);
//                 Clear(SalesWithoutCharge);
//                 Clear(OnlyCD);
//                 Clear(OnlyFC);
//                 Clear(NetSales);
//                 Clear(ExpectedCost);
//                 Clear(TotalExpectedCost);

//                 if (SDate <> 0D) and (EDate <> 0D) then
//                     DateFilter := Format(SDate) + '..' + Format(EDate)
//                 else
//                     if SDate <> 0D then
//                         DateFilter := Format(SDate) + '..'

//                     else
//                         if EDate <> 0D then
//                             DateFilter := '..' + Format(EDate);
//             end;
//         }
//     }

//     requestpage
//     {
//         SaveValues = true;
//         layout
//         {
//             area(Content)
//             {
//                 group(DateFilter)
//                 {
//                     Caption = 'Date Filter';
//                     field(StartDate; SDate)
//                     {
//                         ApplicationArea = All;
//                         ToolTip = 'Start date for the report.';
//                         Caption = 'Start Date';
//                     }
//                     field(EndDate; EDate)
//                     {
//                         ApplicationArea = All;
//                         ToolTip = 'End date for the report.';
//                         Caption = 'End Date';
//                     }
//                 }
//             }
//         }
//     }

//     rendering
//     {
//         layout("Profitability.rdl")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Profitability.rdl';
//         }
//     }

//     trigger OnPreReport()
//     begin
//         Name[1] := 'Sales';
//         Name[2] := 'COGS';
//         Name[3] := 'Non-Invtbl Costs';
//         Name[4] := 'Profit';
//         Name[5] := 'Profit %';
//     end;

//     var
//         SDate: Date;
//         EDate: Date;
//         DateFilter: Text[100];
//         RowNo: Integer;
//         ReportTxt: Label 'Profitability Report';

//         SourceName: Text[100];
//         Total: Decimal;
//         ItemShow: Boolean;

//         Name: array[5] of Text[50];
//         SalesWithoutCharge: array[5] of Decimal;
//         ExpectedCost: array[5] of Decimal;
//         TotalExpectedCost: array[5] of Decimal;
//         OnlyCD: array[5] of Decimal;
//         OnlyFC: array[5] of Decimal;
//         OnlyBR: array[5] of Decimal;
//         OnlyOther: array[5] of Decimal;
//         NetSales: array[5] of Decimal;
//         TempSales, TempCOGS, TempNonInvtblCosts, TempProfit, TempProfitPer, TempExpectedCost : Decimal;
// }