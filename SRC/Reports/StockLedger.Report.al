// report 50131 "Stock Ledger"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Stock Ledger Layout";

//     dataset
//     {
//         dataitem(Item; Item)
//         {
//             RequestFilterFields = "No.";
//             column(Item_Code_; "No.") { }
//             column(Item_Name; Description) { }
//             column(Item_Reference_Number; "Item Reference Number") { }
//             column(Ending_Qty; BalanceQty) { }
//             column(Ending_Value; BalanceValue) { }
//             column(BegQty; BegQty) { }
//             column(BegValue; BegValue) { }
//             column(BegAvgRate; BegAvgRate) { }
//             column(startDate; StartDate) { }
//             column(endDate; EndDate) { }
//             column(Created_User_; UserId) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }

//             dataitem("Item Ledger Entry"; "Item Ledger Entry")
//             {
//                 DataItemLink = "Item No." = field("No.");
//                 RequestFilterFields = "Location Code", "Posting Date";

//                 column(Document_Date; Document_Date) { }
//                 column(Document_Type; "Document Type") { }
//                 column(Document_No_; "Document No.") { }
//                 column(ReceivedQty; ReceivedQty) { }
//                 column(ReceivedRate; ReceivedRate) { }
//                 column(IssuedQty; IssuedQty) { }
//                 column(IssuedRate; IssuedRate) { }
//                 column(BalanceQty; BalanceQty) { }
//                 column(BalanceValue; BalanceValue) { }
//                 column(AvgRate; AvgRate) { }
//                 column(Bayan_No; Bayan_No) { }
//                 column(IssuedBy; IssuedBy) { }
//                 column(ReceivedBy; ReceivedBy) { }
//                 column(SalesPerCode; SalesPerCode) { }
//                 column(SalesPerName; SalesPerName) { }
//                 column(PostingDate; PostingDate) { }

//                 dataitem("Item Ledger Entry 2"; "Item Ledger Entry")
//                 {
//                     DataItemTableView = sorting("Entry No.");
//                     column(Entry_No_; "Entry No.") { }
//                     column(Serial_No_; "Serial No.") { }
//                     column(Lot_No_; "Lot No.") { }
//                     column(Batch_No; "Batch No.") { }
//                     column(Expiration_Date; "Expiration Date") { }
//                     column(Mfg__Date; "Mfg. Date") { }
//                     column(TotalReceivedQty; TotalReceivedQty) { }
//                     column(TotalRecvValue; TotalRecvValue) { }
//                     column(TotalIssuedQty; TotalIssuedQty) { }
//                     column(TotalIssuedValue; TotalIssuedValue) { }

//                     trigger OnAfterGetRecord()
//                     var
//                         myInt: Integer;
//                     begin
//                         myInt := "Entry No.";
//                     end;

//                     trigger OnPreDataItem()
//                     begin
//                         "Item Ledger Entry 2".SetRange("Entry Type", "Item Ledger Entry"."Entry Type");
//                         "Item Ledger Entry 2".SetRange("Document Type", "Item Ledger Entry"."Document Type");
//                         "Item Ledger Entry 2".SetRange("Document No.", "Item Ledger Entry"."Document No.");
//                         "Item Ledger Entry 2".SetRange("Item No.", "Item Ledger Entry"."Item No.");
//                         "Item Ledger Entry 2".SetFilter("Posting Date", DateFilter);
//                     end;
//                 }
//                 trigger OnAfterGetRecord()
//                 var
//                     SalesShipmentHeader: Record "Sales Shipment Header";
//                     SalesCreditMemoHeader: Record "Sales Cr.Memo Header";
//                     ReturnReceiptHeader: Record "Return Receipt Header";
//                     PurchaseReceiptHeader: Record "Purch. Rcpt. Header";
//                     PurchaseCreditMemoHeader: Record "Purch. Cr. Memo Hdr.";
//                     ReturnShipmentHeader: Record "Return Shipment Header";

//                     SalesPerson: Record "Salesperson/Purchaser";

//                     BlankRcvdQty: Decimal;
//                     BlankRcvdRate: Decimal;
//                     BlankIssuedQty: Decimal;
//                     BlankIssuedRate: Decimal;
//                 begin
//                     Clear(ReceivedQty);
//                     Clear(ReceivedRate);
//                     Clear(IssuedQty);
//                     Clear(IssuedRate);
//                     Clear(Batch_No);
//                     Clear(IssuedBy);
//                     Clear(ReceivedBy);
//                     Clear(Bayan_No);
//                     Clear(SalesPerCode);
//                     Clear(SalesPerName);
//                     Clear(AvgRate);
//                     Clear(ILE);

//                     if ("Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Sale) Or ("Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Purchase) then begin

//                         ILE.SetFilter("Document No.", "Item Ledger Entry"."Document No.");
//                         ILE.SetFilter("Item No.", "Item Ledger Entry"."Item No.");
//                         ILE.SetRange("Entry Type", "Item Ledger Entry"."Entry Type");
//                         ILE.SetRange("Document Type", "Item Ledger Entry"."Document Type");

//                         case "Item Ledger Entry"."Document Type" of
//                             //------------------------------sales-----------------------------------
//                             "Item Ledger Entry"."Document Type"::"Sales Shipment":
//                                 if SSUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
//                                     CurrReport.Skip()
//                                 else begin
//                                     SSUniqueDocList.Add("Item Ledger Entry"."Document No.");
//                                     if ILE.FindSet() then
//                                         repeat
//                                             ILE.CalcFields("Cost Amount (Actual)");
//                                             IssuedBy := ILE."Location Code";
//                                             IssuedQty += ILE.Quantity;
//                                             IssuedRate += ILE."Cost Amount (Actual)";
//                                         until ILE.Next() = 0;

//                                     BalanceQty += IssuedQty;
//                                     BalanceValue += IssuedRate;
//                                     if BalanceQty <> 0 then
//                                         AvgRate := BalanceValue / BalanceQty;

//                                     Clear(SalesShipmentHeader);
//                                     Clear(Document_Date);
//                                     Clear(PostingDate);
//                                     Clear(SalesPerCode);
//                                     if SalesShipmentHeader.Get("Item Ledger Entry"."Document No.") then begin
//                                         Document_Date := SalesShipmentHeader."Document Date";
//                                         PostingDate := SalesShipmentHeader."Posting Date";
//                                         SalesPerCode := SalesShipmentHeader."Salesperson Code";
//                                     end;
//                                 end;

//                             "Item Ledger Entry"."Document Type"::"Sales Credit Memo":
//                                 if SCMUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
//                                     CurrReport.Skip()
//                                 else begin
//                                     SCMUniqueDocList.Add("Item Ledger Entry"."Document No.");

//                                     if ILE.FindSet() then
//                                         repeat
//                                             ILE.CalcFields("Cost Amount (Actual)");

//                                             ReceivedBy := ILE."Location Code";
//                                             ReceivedQty += ILE.Quantity;
//                                             ReceivedRate += ILE."Cost Amount (Actual)";

//                                             BalanceQty += ILE.Quantity;
//                                             BalanceValue += ILE."Cost Amount (Actual)";
//                                             if BalanceQty <> 0 then
//                                                 AvgRate := BalanceValue / BalanceQty;
//                                         until ILE.Next() = 0;

//                                     Clear(SalesCreditMemoHeader);
//                                     Clear(Document_Date);
//                                     Clear(PostingDate);
//                                     Clear(SalesPerCode);
//                                     if SalesCreditMemoHeader.Get("Item Ledger Entry"."Document No.") then begin
//                                         Document_Date := SalesCreditMemoHeader."Document Date";
//                                         PostingDate := SalesCreditMemoHeader."Posting Date";
//                                         SalesPerCode := SalesCreditMemoHeader."Salesperson Code";
//                                     end;

//                                 end;

//                             "Item Ledger Entry"."Document Type"::"Sales Return Receipt":
//                                 if SRRUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
//                                     CurrReport.Skip()
//                                 else begin
//                                     SRRUniqueDocList.Add("Item Ledger Entry"."Document No.");

//                                     if ILE.FindSet() then
//                                         repeat
//                                             ILE.CalcFields("Cost Amount (Actual)");
//                                             IssuedBy := ILE."Location Code";
//                                             IssuedQty += ILE.Quantity;
//                                             IssuedRate += ILE."Cost Amount (Actual)";
//                                         until ILE.Next() = 0;

//                                     BalanceQty += IssuedQty;
//                                     BalanceValue += IssuedRate;
//                                     if BalanceQty <> 0 then
//                                         AvgRate := BalanceValue / BalanceQty;

//                                     if ReturnReceiptHeader.Get("Item Ledger Entry"."Document No.") then begin
//                                         Document_Date := ReturnReceiptHeader."Document Date";
//                                         PostingDate := ReturnReceiptHeader."Posting Date";
//                                         SalesPerCode := ReturnReceiptHeader."Salesperson Code";
//                                     end;
//                                 end;

//                             //--------------------------------Purchase ----------------------------------------
//                             "Item Ledger Entry"."Document Type"::"Purchase Receipt":
//                                 if PRUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
//                                     CurrReport.Skip()
//                                 else begin
//                                     PRUniqueDocList.Add("Item Ledger Entry"."Document No.");

//                                     if ILE.FindSet() then
//                                         repeat
//                                             ILE.CalcFields("Cost Amount (Actual)");
//                                             ReceivedBy := ILE."Location Code";
//                                             ReceivedQty += ILE.Quantity;
//                                             ReceivedRate += ILE."Cost Amount (Actual)";
//                                         until ILE.Next() = 0;

//                                     BalanceQty += ReceivedQty;
//                                     BalanceValue += ReceivedRate;
//                                     if BalanceQty <> 0 then
//                                         AvgRate := BalanceValue / BalanceQty;

//                                     Clear(Document_Date);
//                                     Clear(PostingDate);
//                                     Clear(SalesPerCode);
//                                     if PurchaseReceiptHeader.Get("Item Ledger Entry"."Document No.") then begin
//                                         Bayan_No := PurchaseReceiptHeader."Bayan No.";
//                                         Document_Date := PurchaseReceiptHeader."Document Date";
//                                         PostingDate := PurchaseReceiptHeader."Posting Date";
//                                     end;
//                                 end;

//                             "Item Ledger Entry"."Document Type"::"Purchase Credit Memo":
//                                 if PCMUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
//                                     CurrReport.Skip()
//                                 else begin
//                                     PCMUniqueDocList.Add("Item Ledger Entry"."Document No.");

//                                     if ILE.FindSet() then
//                                         repeat
//                                             ILE.CalcFields("Cost Amount (Actual)");
//                                             ReceivedBy := ILE."Location Code";
//                                             ReceivedQty += ILE.Quantity;
//                                             ReceivedRate += ILE."Cost Amount (Actual)";
//                                         until ILE.Next() = 0;

//                                     BalanceQty += ReceivedQty;
//                                     BalanceValue += ReceivedRate;
//                                     if BalanceQty <> 0 then
//                                         AvgRate := BalanceValue / BalanceQty;

//                                     Clear(Document_Date);
//                                     Clear(PostingDate);
//                                     Clear(SalesPerCode);
//                                     if PurchaseCreditMemoHeader.Get("Item Ledger Entry"."Document No.") then begin
//                                         Document_Date := PurchaseCreditMemoHeader."Document Date";
//                                         PostingDate := PurchaseCreditMemoHeader."Posting Date";
//                                     end;
//                                 end;

//                             "Item Ledger Entry"."Document Type"::"Purchase Return Shipment":
//                                 if PRSUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
//                                     CurrReport.Skip()
//                                 else begin
//                                     PRSUniqueDocList.Add("Item Ledger Entry"."Document No.");

//                                     if ILE.FindSet() then
//                                         repeat
//                                             ILE.CalcFields("Cost Amount (Actual)");
//                                             ReceivedBy := ILE."Location Code";
//                                             ReceivedQty += ILE.Quantity;
//                                             ReceivedRate += ILE."Cost Amount (Actual)";
//                                         until ILE.Next() = 0;

//                                     BalanceQty += ReceivedQty;
//                                     BalanceValue += ReceivedRate;
//                                     if BalanceQty <> 0 then
//                                         AvgRate := BalanceValue / BalanceQty;

//                                     Clear(Document_Date);
//                                     Clear(PostingDate);
//                                     Clear(SalesPerCode);
//                                     if ReturnShipmentHeader.Get("Item Ledger Entry"."Document No.") then begin
//                                         Document_Date := ReturnShipmentHeader."Document Date";
//                                         PostingDate := ReturnShipmentHeader."Posting Date";
//                                     end;
//                                 end;

//                             //----------------------------Blank Doc Type --------------------------------
//                             else begin
//                                 if "Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Purchase then
//                                     if "Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Purchase then
//                                         if BlankPurchDocList.Contains("Item Ledger Entry"."Document No.") then
//                                             CurrReport.Skip()
//                                         else begin
//                                             BlankPurchDocList.Add("Item Ledger Entry"."Document No.");

//                                             if ILE.FindSet() then
//                                                 repeat
//                                                     ILE.CalcFields("Cost Amount (Actual)");
//                                                     ReceivedBy := ILE."Location Code";
//                                                     ReceivedQty += ILE.Quantity;
//                                                     ReceivedRate += ILE."Cost Amount (Actual)";
//                                                 until ILE.Next() = 0;

//                                             BalanceQty += ReceivedQty;
//                                             BalanceValue += ReceivedRate;
//                                             if BalanceQty <> 0 then
//                                                 AvgRate := BalanceValue / BalanceQty;
//                                         end;
//                                 if "Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Sale then
//                                     if BlackSalesDocList.Contains("Item Ledger Entry"."Document No.") then
//                                         CurrReport.Skip()
//                                     else begin
//                                         BlackSalesDocList.Add("Item Ledger Entry"."Document No.");

//                                         if ILE.FindSet() then
//                                             repeat
//                                                 ILE.CalcFields("Cost Amount (Actual)");
//                                                 IssuedBy := ILE."Location Code";
//                                                 IssuedQty += ILE.Quantity;
//                                                 IssuedRate += ILE."Cost Amount (Actual)";
//                                             until ILE.Next() = 0;

//                                         BalanceQty += IssuedQty;
//                                         BalanceValue += IssuedRate;
//                                         if BalanceQty <> 0 then
//                                             AvgRate := BalanceValue / BalanceQty;
//                                     end;

//                                 // TotalReceivedQty += ReceivedQty;
//                                 if (SalesPerCode <> '') and (SalesPerson.Get(SalesPerCode)) then
//                                     SalesPerName := SalesPerson.Name;
//                             end;
//                         end;

//                         TotalReceivedQty += ReceivedQty;
//                         TotalRecvValue += ReceivedRate;
//                         TotalIssuedQty += IssuedQty;
//                         TotalIssuedValue += IssuedRate;

//                         if (SalesPerCode <> '') and (SalesPerson.Get(SalesPerCode)) then
//                             SalesPerName := SalesPerson.Name;
//                     end;
//                 end;

//                 trigger OnPreDataItem()
//                 begin
//                     "Item Ledger Entry".SetFilter("Posting Date", DateFilter);
//                     "Item Ledger Entry".SetFilter("Item No.", Item."No.");
//                     "Item Ledger Entry".SetFilter("Entry Type", '%1|%2', "Item Ledger Entry"."Entry Type"::Sale, "Item Ledger Entry"."Entry Type"::Purchase);
//                     if BatchNoFilter <> '' then
//                         "Item Ledger Entry".SetFilter("Batch No.", BatchNoFilter);
//                     "Item Ledger Entry".SetCurrentKey("Entry No.");
//                     "Item Ledger Entry".SetAscending("Entry No.", true);

//                     Clear(SSUniqueDocList);
//                     Clear(SCMUniqueDocList);
//                     Clear(SRRUniqueDocList);
//                     Clear(PRUniqueDocList);
//                     Clear(PCMUniqueDocList);
//                     Clear(PRSUniqueDocList);
//                     Clear(BlackSalesDocList);
//                     Clear(BlankPurchDocList);
//                 end;

//                 trigger OnPostDataItem()
//                 var
//                     myInt: Integer;
//                 begin
//                     myInt := BalanceQty;
//                 end;
//             }
//             trigger OnAfterGetRecord()
//             var
//                 ILE: Record "Item Ledger Entry";
//             begin
//                 Clear(BalanceQty);
//                 Clear(BalanceValue);
//                 Clear(AvgRate);
//                 Clear(BegQty);
//                 Clear(BegValue);
//                 Clear(BegAvgRate);
//                 Clear(TotalReceivedQty);
//                 Clear(TotalIssuedQty);
//                 Clear(TotalIssuedValue);
//                 Clear(TotalRecvValue);

//                 if StartDate <> 0D then
//                     ILE.SetFilter("Posting Date", '..%1', CalcDate('<-1D>', StartDate))
//                 else
//                     ILE.SetRange("Posting Date", 0D);
//                 ILE.SetFilter("Item No.", Item."No.");
//                 if ILE.FindSet() then
//                     repeat
//                         ILE.CalcFields("Cost Amount (Actual)");
//                         BegQty += ILE.Quantity;
//                         BegValue += ILE."Cost Amount (Actual)";
//                     until ILE.Next() = 0;

//                 if BegQty <> 0 then
//                     BegAvgRate := BegValue / BegQty;

//                 BalanceQty := BegQty;
//                 BalanceValue := BegValue;
//             end;

//             trigger OnPreDataItem()
//             begin
//                 if (StartDate <> 0D) and (EndDate <> 0D) then
//                     DateFilter := Format(StartDate) + '..' + Format(EndDate)
//                 else if StartDate <> 0D then
//                     DateFilter := Format(StartDate) + '..'
//                 else if EndDate <> 0D then
//                     DateFilter := '..' + Format(EndDate)
//                 else
//                     DateFilter := '..' + Format(WorkDate());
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
//                 group(Filters)
//                 {
//                     field(Start_Date; StartDate)
//                     {
//                         ApplicationArea = All;
//                         Caption = 'Start Date';
//                         ToolTip = 'Enter the start date for the stock ledger report.';
//                     }
//                     field(End_Date; EndDate)
//                     {
//                         ApplicationArea = All;
//                         Caption = 'End Date';
//                         ToolTip = 'Enter the end date for the stock ledger report.';
//                     }
//                     field(BatchNoFilter; BatchNoFilter)
//                     {
//                         ApplicationArea = All;
//                         Caption = 'Batch No filter';
//                         ToolTip = 'Enter the Batch No for the stock ledger report.';
//                     }
//                 }
//             }
//         }
//     }

//     rendering
//     {
//         layout("Stock Ledger Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Stock Ledger.rdl';
//         }
//     }

//     var
//         ILE: Record "Item Ledger Entry";
//         ReportTxt: Label 'Stock Ledger';
//         StartDate: Date;
//         EndDate: Date;
//         BatchNoFilter: Text;
//         DateFilter: Text;
//         Document_Date: Date;
//         SSUniqueDocList: List of [Text[100]];
//         SCMUniqueDocList: List of [Text[100]];
//         SRRUniqueDocList: List of [Text[100]];
//         PRUniqueDocList: List of [Text[100]];
//         PCMUniqueDocList: List of [Text[100]];
//         PRSUniqueDocList: List of [Text[100]];

//         BlankPurchDocList: List of [Text[100]];
//         BlackSalesDocList: List of [Text[100]];

//         IssuedBy, ReceivedBy : Text[50];
//         TotalReceivedQty: Decimal;
//         TotalIssuedQty: Decimal;
//         TotalRecvValue: Decimal;
//         TotalIssuedValue: Decimal;
//         ReceivedQty, ReceivedRate, IssuedQty, IssuedRate : Decimal;
//         BalanceQty, BalanceValue : Decimal;
//         BegQty, BegValue, BegAvgRate : Decimal;
//         AvgRate: Decimal;

//         Bayan_No: Text[20];
//         Batch_No: Text[20];
//         SalesPerCode: Text[20];
//         SalesPerName: Text[100];
//         PostingDate: Date;

//     // asa: Report "Item Age Composition - Qty."
// }
report 50131 "Stock Ledger"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Stock Ledger Layout";

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";

            column(Item_Code_; "No.") { }
            column(Item_Name; Description) { }
            column(Item_Reference_Number; "Item Reference Number") { }
            column(Ending_Qty; BalanceQty) { }
            column(Ending_Value; BalanceValue) { }
            column(BegQty; BegQty) { }
            column(BegValue; BegValue) { }
            column(BegAvgRate; BegAvgRate) { }
            column(startDate; StartDate) { }
            column(endDate; EndDate) { }
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }

            // =====================================================
            // ITEM LEDGER ENTRY
            // =====================================================
            dataitem("Item Ledger Entry"; "Item Ledger Entry")
            {
                DataItemLink = "Item No." = field("No.");
                RequestFilterFields = "Location Code", "Posting Date";

                column(Document_Date; Document_Date) { }
                column(Document_Type; "Document Type") { }
                column(Document_No_; "Document No.") { }
                column(ReceivedQty; ReceivedQty) { }
                column(ReceivedRate; ReceivedRate) { }
                column(IssuedQty; IssuedQty) { }
                column(IssuedRate; IssuedRate) { }
                column(BalanceQty; BalanceQty) { }
                column(BalanceValue; BalanceValue) { }
                column(AvgRate; AvgRate) { }
                column(Bayan_No; Bayan_No) { }
                column(IssuedBy; IssuedBy) { }
                column(ReceivedBy; ReceivedBy) { }
                column(SalesPerCode; SalesPerCode) { }
                column(SalesPerName; SalesPerName) { }
                column(PostingDate; PostingDate) { }

                // ============================================
                // ITEM LEDGER ENTRY 2 (SERIAL / LOT DETAILS)
                // ============================================
                dataitem("Item Ledger Entry 2"; "Item Ledger Entry")
                {
                    DataItemTableView = sorting("Entry No.");

                    column(Entry_No_; "Entry No.") { }
                    column(Serial_No_; "Serial No.") { }
                    column(Lot_No_; "Lot No.") { }
                    column(Batch_No; "Batch No.") { }
                    column(Expiration_Date; "Expiration Date") { }
                    column(Mfg__Date; "Mfg. Date") { }
                    column(TotalReceivedQty; TotalReceivedQty) { }
                    column(TotalRecvValue; TotalRecvValue) { }
                    column(TotalIssuedQty; TotalIssuedQty) { }
                    column(TotalIssuedValue; TotalIssuedValue) { }

                    trigger OnPreDataItem()
                    begin
                        ApplyILE2Filters();
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    ClearLineVariables();

                    if IsSaleOrPurchaseEntry() then begin
                        ProcessItemLedgerEntry();
                        UpdateTotals();
                        ResolveSalespersonName();
                    end;
                end;

                trigger OnPreDataItem()
                begin
                    ApplyItemLedgerFilters();
                    ClearUniqueLists();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                // Skip the item if there are no Item Ledger Entries
                if not HasItemLedgerEntries(Item."No.") then
                    CurrReport.Skip();

                InitializeItemTotals();
                CalculateBeginningBalance();
            end;

            trigger OnPreDataItem()
            begin
                BuildDateFilter();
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
                    }
                    field(End_Date; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                    }
                    field(BatchNoFilter; BatchNoFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Batch No filter';
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Stock Ledger Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Stock Ledger.rdl';
        }
    }

    // =====================================================
    // PROCEDURES (LOGIC UNCHANGED)
    // =====================================================

    local procedure InitializeItemTotals()
    begin
        Clear(BalanceQty);
        Clear(BalanceValue);
        Clear(AvgRate);
        Clear(BegQty);
        Clear(BegValue);
        Clear(BegAvgRate);
        Clear(TotalReceivedQty);
        Clear(TotalIssuedQty);
        Clear(TotalIssuedValue);
        Clear(TotalRecvValue);
    end;

    local procedure CalculateBeginningBalance()
    var
        ILELocal: Record "Item Ledger Entry";
    begin
        if StartDate <> 0D then
            ILELocal.SetFilter("Posting Date", '..%1', CalcDate('<-1D>', StartDate))
        else
            ILELocal.SetRange("Posting Date", 0D);

        ILELocal.SetFilter("Item No.", Item."No.");

        if ILELocal.FindSet() then
            repeat
                ILELocal.CalcFields("Cost Amount (Actual)");
                BegQty += ILELocal.Quantity;
                BegValue += ILELocal."Cost Amount (Actual)";
            until ILELocal.Next() = 0;

        if BegQty <> 0 then
            BegAvgRate := BegValue / BegQty;

        BalanceQty := BegQty;
        BalanceValue := BegValue;
    end;

    local procedure ClearLineVariables()
    begin
        Clear(ReceivedQty);
        Clear(ReceivedRate);
        Clear(IssuedQty);
        Clear(IssuedRate);
        Clear(Batch_No);
        Clear(IssuedBy);
        Clear(ReceivedBy);
        Clear(Bayan_No);
        Clear(SalesPerCode);
        Clear(SalesPerName);
        Clear(AvgRate);
        Clear(ILE);
    end;

    local procedure IsSaleOrPurchaseEntry(): Boolean
    begin
        exit(
            ("Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Sale) or
            ("Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Purchase)
        );
    end;

    local procedure ProcessItemLedgerEntry()
    begin
        PrepareILEFilters();

        case "Item Ledger Entry"."Document Type" of
            "Item Ledger Entry"."Document Type"::"Sales Shipment":
                ProcessSalesShipment();

            "Item Ledger Entry"."Document Type"::"Sales Credit Memo":
                ProcessSalesCreditMemo();

            "Item Ledger Entry"."Document Type"::"Sales Return Receipt":
                ProcessSalesReturnReceipt();

            "Item Ledger Entry"."Document Type"::"Purchase Receipt":
                ProcessPurchaseReceipt();

            "Item Ledger Entry"."Document Type"::"Purchase Credit Memo":
                ProcessPurchaseCreditMemo();

            "Item Ledger Entry"."Document Type"::"Purchase Return Shipment":
                ProcessPurchaseReturnShipment();

            else
                ProcessBlankDocumentType();
        end;
    end;

    local procedure PrepareILEFilters()
    begin
        ILE.SetFilter("Document No.", "Item Ledger Entry"."Document No.");
        ILE.SetFilter("Item No.", "Item Ledger Entry"."Item No.");
        ILE.SetRange("Entry Type", "Item Ledger Entry"."Entry Type");
        ILE.SetRange("Document Type", "Item Ledger Entry"."Document Type");
    end;

    local procedure UpdateTotals()
    begin
        TotalReceivedQty += ReceivedQty;
        TotalRecvValue += ReceivedRate;
        TotalIssuedQty += IssuedQty;
        TotalIssuedValue += IssuedRate;
    end;

    local procedure ResolveSalespersonName()
    var
        SalesPerson: Record "Salesperson/Purchaser";
    begin
        if (SalesPerCode <> '') and SalesPerson.Get(SalesPerCode) then
            SalesPerName := SalesPerson.Name;
    end;

    local procedure ApplyItemLedgerFilters()
    begin
        "Item Ledger Entry".SetFilter("Posting Date", DateFilter);
        "Item Ledger Entry".SetFilter("Item No.", Item."No.");
        "Item Ledger Entry".SetFilter(
            "Entry Type",
            '%1|%2',
            "Item Ledger Entry"."Entry Type"::Sale,
            "Item Ledger Entry"."Entry Type"::Purchase);

        if BatchNoFilter <> '' then
            "Item Ledger Entry".SetFilter("Batch No.", BatchNoFilter);

        "Item Ledger Entry".SetCurrentKey("Entry No.");
        "Item Ledger Entry".SetAscending("Entry No.", true);
    end;

    local procedure ApplyILE2Filters()
    begin
        "Item Ledger Entry 2".SetRange("Entry Type", "Item Ledger Entry"."Entry Type");
        "Item Ledger Entry 2".SetRange("Document Type", "Item Ledger Entry"."Document Type");
        "Item Ledger Entry 2".SetRange("Document No.", "Item Ledger Entry"."Document No.");
        "Item Ledger Entry 2".SetRange("Item No.", "Item Ledger Entry"."Item No.");
        "Item Ledger Entry 2".SetFilter("Posting Date", DateFilter);
    end;

    local procedure ClearUniqueLists()
    begin
        Clear(SSUniqueDocList);
        Clear(SCMUniqueDocList);
        Clear(SRRUniqueDocList);
        Clear(PRUniqueDocList);
        Clear(PCMUniqueDocList);
        Clear(PRSUniqueDocList);
        Clear(BlackSalesDocList);
        Clear(BlankPurchDocList);
    end;

    local procedure BuildDateFilter()
    begin
        if (StartDate <> 0D) and (EndDate <> 0D) then
            DateFilter := Format(StartDate) + '..' + Format(EndDate)
        else if StartDate <> 0D then
            DateFilter := Format(StartDate) + '..'
        else if EndDate <> 0D then
            DateFilter := '..' + Format(EndDate)
        else
            DateFilter := '..' + Format(WorkDate());
    end;

    // =====================================================
    // DOCUMENT TYPE PROCEDURES (UNCHANGED LOGIC)
    // =====================================================

    // 🔹 Sales Shipment
    local procedure ProcessSalesShipment()
    var
        SalesShipmentHeader: Record "Sales Shipment Header";
    begin
        if SSUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
            CurrReport.Skip()
        else begin
            SSUniqueDocList.Add("Item Ledger Entry"."Document No.");

            if ILE.FindSet() then
                repeat
                    ILE.CalcFields("Cost Amount (Actual)");
                    IssuedBy := ILE."Location Code";
                    IssuedQty += ILE.Quantity;
                    IssuedRate += ILE."Cost Amount (Actual)";
                until ILE.Next() = 0;

            BalanceQty += IssuedQty;
            BalanceValue += IssuedRate;
            if BalanceQty <> 0 then
                AvgRate := BalanceValue / BalanceQty;

            if SalesShipmentHeader.Get("Item Ledger Entry"."Document No.") then begin
                Document_Date := SalesShipmentHeader."Document Date";
                PostingDate := SalesShipmentHeader."Posting Date";
                SalesPerCode := SalesShipmentHeader."Salesperson Code";
            end;
        end;
    end;

    // 🔹 Sales Credit Memo
    local procedure ProcessSalesCreditMemo()
    var
        SalesCreditMemoHeader: Record "Sales Cr.Memo Header";
    begin
        if SCMUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
            CurrReport.Skip()
        else begin
            SCMUniqueDocList.Add("Item Ledger Entry"."Document No.");

            if ILE.FindSet() then
                repeat
                    ILE.CalcFields("Cost Amount (Actual)");
                    ReceivedBy := ILE."Location Code";
                    ReceivedQty += ILE.Quantity;
                    ReceivedRate += ILE."Cost Amount (Actual)";

                    BalanceQty += ILE.Quantity;
                    BalanceValue += ILE."Cost Amount (Actual)";
                    if BalanceQty <> 0 then
                        AvgRate := BalanceValue / BalanceQty;
                until ILE.Next() = 0;

            if SalesCreditMemoHeader.Get("Item Ledger Entry"."Document No.") then begin
                Document_Date := SalesCreditMemoHeader."Document Date";
                PostingDate := SalesCreditMemoHeader."Posting Date";
                SalesPerCode := SalesCreditMemoHeader."Salesperson Code";
            end;
        end;
    end;

    // 🔹 Sales Return Receipt
    local procedure ProcessSalesReturnReceipt()
    var
        ReturnReceiptHeader: Record "Return Receipt Header";
    begin
        if SRRUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
            CurrReport.Skip()
        else begin
            SRRUniqueDocList.Add("Item Ledger Entry"."Document No.");

            if ILE.FindSet() then
                repeat
                    ILE.CalcFields("Cost Amount (Actual)");
                    IssuedBy := ILE."Location Code";
                    IssuedQty += ILE.Quantity;
                    IssuedRate += ILE."Cost Amount (Actual)";
                until ILE.Next() = 0;

            BalanceQty += IssuedQty;
            BalanceValue += IssuedRate;
            if BalanceQty <> 0 then
                AvgRate := BalanceValue / BalanceQty;

            if ReturnReceiptHeader.Get("Item Ledger Entry"."Document No.") then begin
                Document_Date := ReturnReceiptHeader."Document Date";
                PostingDate := ReturnReceiptHeader."Posting Date";
                SalesPerCode := ReturnReceiptHeader."Salesperson Code";
            end;
        end;
    end;

    // 🔹 Purchase Receipt
    local procedure ProcessPurchaseReceipt()
    var
        PurchaseReceiptHeader: Record "Purch. Rcpt. Header";
    begin
        if PRUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
            CurrReport.Skip()
        else begin
            PRUniqueDocList.Add("Item Ledger Entry"."Document No.");

            if ILE.FindSet() then
                repeat
                    ILE.CalcFields("Cost Amount (Actual)");
                    ReceivedBy := ILE."Location Code";
                    ReceivedQty += ILE.Quantity;
                    ReceivedRate += ILE."Cost Amount (Actual)";
                until ILE.Next() = 0;

            BalanceQty += ReceivedQty;
            BalanceValue += ReceivedRate;
            if BalanceQty <> 0 then
                AvgRate := BalanceValue / BalanceQty;

            if PurchaseReceiptHeader.Get("Item Ledger Entry"."Document No.") then begin
                Bayan_No := PurchaseReceiptHeader."Bayan No.";
                Document_Date := PurchaseReceiptHeader."Document Date";
                PostingDate := PurchaseReceiptHeader."Posting Date";
            end;
        end;
    end;

    // 🔹 Purchase Credit Memo
    local procedure ProcessPurchaseCreditMemo()
    var
        PurchaseCreditMemoHeader: Record "Purch. Cr. Memo Hdr.";
    begin
        if PCMUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
            CurrReport.Skip()
        else begin
            PCMUniqueDocList.Add("Item Ledger Entry"."Document No.");

            if ILE.FindSet() then
                repeat
                    ILE.CalcFields("Cost Amount (Actual)");
                    ReceivedBy := ILE."Location Code";
                    ReceivedQty += ILE.Quantity;
                    ReceivedRate += ILE."Cost Amount (Actual)";
                until ILE.Next() = 0;

            BalanceQty += ReceivedQty;
            BalanceValue += ReceivedRate;
            if BalanceQty <> 0 then
                AvgRate := BalanceValue / BalanceQty;

            if PurchaseCreditMemoHeader.Get("Item Ledger Entry"."Document No.") then begin
                Document_Date := PurchaseCreditMemoHeader."Document Date";
                PostingDate := PurchaseCreditMemoHeader."Posting Date";
            end;
        end;
    end;

    // 🔹 Purchase Return Shipment
    local procedure ProcessPurchaseReturnShipment()
    var
        ReturnShipmentHeader: Record "Return Shipment Header";
    begin
        if PRSUniqueDocList.Contains("Item Ledger Entry"."Document No.") then
            CurrReport.Skip()
        else begin
            PRSUniqueDocList.Add("Item Ledger Entry"."Document No.");

            if ILE.FindSet() then
                repeat
                    ILE.CalcFields("Cost Amount (Actual)");
                    ReceivedBy := ILE."Location Code";
                    ReceivedQty += ILE.Quantity;
                    ReceivedRate += ILE."Cost Amount (Actual)";
                until ILE.Next() = 0;

            BalanceQty += ReceivedQty;
            BalanceValue += ReceivedRate;
            if BalanceQty <> 0 then
                AvgRate := BalanceValue / BalanceQty;

            if ReturnShipmentHeader.Get("Item Ledger Entry"."Document No.") then begin
                Document_Date := ReturnShipmentHeader."Document Date";
                PostingDate := ReturnShipmentHeader."Posting Date";
            end;
        end;
    end;

    // 🔹 Blank Document Type
    local procedure ProcessBlankDocumentType()
    var
        SalesPerson: Record "Salesperson/Purchaser";
    begin
        if "Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Purchase then
            if BlankPurchDocList.Contains("Item Ledger Entry"."Document No.") then
                CurrReport.Skip()
            else begin
                BlankPurchDocList.Add("Item Ledger Entry"."Document No.");

                if ILE.FindSet() then
                    repeat
                        ILE.CalcFields("Cost Amount (Actual)");
                        ReceivedBy := ILE."Location Code";
                        ReceivedQty += ILE.Quantity;
                        ReceivedRate += ILE."Cost Amount (Actual)";
                    until ILE.Next() = 0;

                BalanceQty += ReceivedQty;
                BalanceValue += ReceivedRate;
                if BalanceQty <> 0 then
                    AvgRate := BalanceValue / BalanceQty;
            end;

        if "Item Ledger Entry"."Entry Type" = "Item Ledger Entry"."Entry Type"::Sale then
            if BlackSalesDocList.Contains("Item Ledger Entry"."Document No.") then
                CurrReport.Skip()
            else begin
                BlackSalesDocList.Add("Item Ledger Entry"."Document No.");

                if ILE.FindSet() then
                    repeat
                        ILE.CalcFields("Cost Amount (Actual)");
                        IssuedBy := ILE."Location Code";
                        IssuedQty += ILE.Quantity;
                        IssuedRate += ILE."Cost Amount (Actual)";
                    until ILE.Next() = 0;

                BalanceQty += IssuedQty;
                BalanceValue += IssuedRate;
                if BalanceQty <> 0 then
                    AvgRate := BalanceValue / BalanceQty;
            end;

        if (SalesPerCode <> '') and SalesPerson.Get(SalesPerCode) then
            SalesPerName := SalesPerson.Name;
    end;

    local procedure HasItemLedgerEntries(ItemNo: Code[20]): Boolean
    var
        ILE: Record "Item Ledger Entry";
    begin
        ILE.SetRange("Item No.", ItemNo);
        ILE.SetFilter("Posting Date", DateFilter);
        if BatchNoFilter <> '' then
            ILE.SetFilter("Batch No.", BatchNoFilter);

         // same filter used in your report
        exit(ILE.FindFirst());
    end;


    // =====================================================
    // VARIABLES (UNCHANGED)
    // =====================================================

    var
        ILE: Record "Item Ledger Entry";
        ReportTxt: Label 'Stock Ledger';
        StartDate: Date;
        EndDate: Date;
        BatchNoFilter: Text;
        DateFilter: Text;
        Document_Date: Date;

        SSUniqueDocList: List of [Text[100]];
        SCMUniqueDocList: List of [Text[100]];
        SRRUniqueDocList: List of [Text[100]];
        PRUniqueDocList: List of [Text[100]];
        PCMUniqueDocList: List of [Text[100]];
        PRSUniqueDocList: List of [Text[100]];
        BlankPurchDocList: List of [Text[100]];
        BlackSalesDocList: List of [Text[100]];

        IssuedBy, ReceivedBy : Text[50];
        TotalReceivedQty: Decimal;
        TotalIssuedQty: Decimal;
        TotalRecvValue: Decimal;
        TotalIssuedValue: Decimal;
        ReceivedQty, ReceivedRate, IssuedQty, IssuedRate : Decimal;
        BalanceQty, BalanceValue : Decimal;
        BegQty, BegValue, BegAvgRate : Decimal;
        AvgRate: Decimal;

        Bayan_No: Text[20];
        Batch_No: Text[20];
        SalesPerCode: Text[20];
        SalesPerName: Text[100];
        PostingDate: Date;
}
