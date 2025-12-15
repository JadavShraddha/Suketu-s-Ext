reportextension 50109 "Inv Vend Purch Ext" extends "Inventory - Vendor Purchases"
{
    dataset
    {
        add(ReportHeader)
        {
            column(TotalMonths; TotalMonth) { }
            column(MonthHeader1; MonthHdr[1]) { }
            column(MonthHeader2; MonthHdr[2]) { }
            column(MonthHeader3; MonthHdr[3]) { }
            column(MonthHeader4; MonthHdr[4]) { }
            column(MonthHeader5; MonthHdr[5]) { }

            column(MonthHeader6; MonthHdr[6]) { }
            column(MonthHeader7; MonthHdr[7]) { }
            column(MonthHeader8; MonthHdr[8]) { }
            column(MonthHeader9; MonthHdr[9]) { }
            column(MonthHeader10; MonthHdr[10]) { }
            column(MonthHeader11; MonthHdr[11]) { }
            column(MonthHeader12; MonthHdr[12]) { }
        }

        add(Item)
        {
            column(Item_Reference_Number; "Item Reference Number") { }
            column(Base_Unit_of_Measure; "Base Unit of Measure") { }
            column(Item_Category_Code; "Item Category Code") { }
            column(Item_Ref; Item_Ref) { }
            column(StartDate; StartDate) { }
            column(EndDate; EndDate) { }

        }

        modify(item)
        {
            RequestFilterFields = "Item Category Code";
            trigger OnAfterAfterGetRecord()
            var
                Item_Category: Record "Item Category";
                VE: Record "Value Entry";
                i: Integer;
                TempDate: Date;
            begin
                Clear(Item_Ref);
                Clear(QtyMonthList);
                if Item_Category.Get("Item Category Code") then
                    Item_Ref := Item_Category."Parent Category";

                TempDate := StartDate;
                for i := 1 to TotalMonth do begin

                    VE.SetRange("Item Ledger Entry Type", VE."Item Ledger Entry Type"::Purchase);
                    VE.SetFilter("Item No.", Item."No.");
                    if i <> TotalMonth then
                        VE.SetRange("Posting Date", TempDate, CalcDate('<1M>-1D', TempDate))
                    else
                        VE.SetRange("Posting Date", TempDate, EndDate);
                    if VE.FindSet() then
                        repeat
                            QtyMonthList[i] += VE."Invoiced Quantity";
                        until VE.Next() = 0;
                    TempDate := CalcDate('<1M>', TempDate);
                end;

                for i := 1 to TotalMonth do begin
                    TotalMonthQtyList[i] += QtyMonthList[i];
                end;
            end;

            trigger OnBeforePreDataItem()
            begin
                Clear(QtyMonthList);
                if FilterWithChild <> '' then
                    Item.SetFilter("Item Category Code", FilterWithChild);
            end;
        }

        add(Integer)
        {
            column(AmountExcl_VAT; AmountExcl_VAT)
            {
                AutoFormatType = 1;
            }
            column(AmountIncl_VAT; AmountIncl_VAT)
            {
                AutoFormatType = 1;
            }
            column(Vat_Amount; Vat_Amount)
            {
                AutoFormatType = 1;
            }
            column(Month1Qty; QtyMonthList[1]) { }
            column(Month2Qty; QtyMonthList[2]) { }
            column(Month3Qty; QtyMonthList[3]) { }
            column(Month4Qty; QtyMonthList[4]) { }
            column(Month5Qty; QtyMonthList[5]) { }
            column(Month6Qty; QtyMonthList[6]) { }
            column(Month7Qty; QtyMonthList[7]) { }
            column(Month8Qty; QtyMonthList[8]) { }
            column(Month9Qty; QtyMonthList[9]) { }
            column(Month10Qty; QtyMonthList[10]) { }
            column(Month11Qty; QtyMonthList[11]) { }
            column(Month12Qty; QtyMonthList[12]) { }

            column(MonthTtl1; TotalMonthQtyList[1]) { }
            column(MonthTtl2; TotalMonthQtyList[2]) { }
            column(MonthTtl3; TotalMonthQtyList[3]) { }
            column(MonthTtl4; TotalMonthQtyList[4]) { }
            column(MonthTtl5; TotalMonthQtyList[5]) { }
            column(MonthTtl6; TotalMonthQtyList[6]) { }
            column(MonthTtl7; TotalMonthQtyList[7]) { }
            column(MonthTtl8; TotalMonthQtyList[8]) { }
            column(MonthTtl9; TotalMonthQtyList[9]) { }
            column(MonthTtl10; TotalMonthQtyList[10]) { }
            column(MonthTtl11; TotalMonthQtyList[11]) { }
            column(MonthTtl12; TotalMonthQtyList[12]) { }
        }

        modify("Value Entry")
        {
            trigger OnAfterAfterGetRecord()
            var
                PurchInvLine: Record "Purch. Inv. Line";
                PurchRcptLine: Record "Purch. Rcpt. Line";
                ReturnShipLine: Record "Return Shipment Line";
                PurchCrMemoLine: Record "Purch. Cr. Memo Line";
                Item: Record Item;
                QtySign: Integer;
                VatAmt: Decimal;
                KeyText: Text[100];
                MonthIndex: Integer;
            begin
                If (Item.Get(Item."No.")) or not (Item.Type = Item.Type::Inventory) then
                    exit;

                if "Value Entry"."Invoiced Quantity" < 0 then
                    QtySign := -1
                else
                    QtySign := 1;

                KeyText := Format("Value Entry"."Document Type") + '|' + "Value Entry"."Document No." + '|' + Format("Value Entry"."Document Line No.");

                // Check if already processed
                if ProcessedLines.ContainsKey(KeyText) then
                    exit;

                // if (StartDate <> 0D) and (EndDate <> 0D) then begin
                //     MonthIndex := (DATE2DMY("Posting Date", 3) - DATE2DMY(StartDate, 3)) * 12 +
                //                   (DATE2DMY("Posting Date", 2) - DATE2DMY(StartDate, 2)) + 1;
                //     if (MonthIndex >= 1) and (MonthIndex <= TotalMonth) then
                //         QtyMonthList[MonthIndex] += ("Value Entry"."Invoiced Quantity");
                // end;

                ProcessedLines.Add(KeyText, true);

                case "Value Entry"."Document Type" of
                    "Value Entry"."Document Type"::"Purchase Invoice":
                        if PurchInvLine.Get("Document No.", "Document Line No.") then begin
                            AmountIncl_VAT += PurchInvLine."Amount Including VAT";
                            AmountExcl_VAT += PurchInvLine.Amount;
                            Vat_Amount += PurchInvLine."Amount Including VAT" - PurchInvLine.Amount;
                        end;

                    "Value Entry"."Document Type"::"Purchase Receipt":
                        if PurchRcptLine.Get("Document No.", "Document Line No.") then begin
                            AmountExcl_VAT += (PurchRcptLine."VAT Base Amount" * QtySign);
                            VatAmt := (((PurchRcptLine."VAT Base Amount" * PurchRcptLine."VAT %") / 100) * QtySign);
                            Vat_Amount += VatAmt;
                            AmountIncl_VAT += ((PurchRcptLine."VAT Base Amount" + VatAmt) * QtySign);
                        end;

                    "Value Entry"."Document Type"::"Purchase Return Shipment":
                        if ReturnShipLine.Get("Document No.", "Document Line No.") then begin
                            AmountExcl_VAT += (ReturnShipLine."VAT Base Amount" * QtySign);
                            VatAmt := (ReturnShipLine."VAT Base Amount" * ReturnShipLine."VAT %") / 100;
                            Vat_Amount += (VatAmt * QtySign);
                            AmountIncl_VAT += ((ReturnShipLine."VAT Base Amount" + VatAmt) * QtySign);
                        end;

                    "Value Entry"."Document Type"::"Purchase Credit Memo":
                        if PurchCrMemoLine.Get("Document No.", "Document Line No.") then begin
                            AmountIncl_VAT += (PurchCrMemoLine."Amount Including VAT" * QtySign);
                            AmountExcl_VAT += (PurchCrMemoLine.Amount * QtySign);
                            Vat_Amount += ((PurchCrMemoLine."Amount Including VAT" - PurchCrMemoLine.Amount) * QtySign);
                        end;
                end;
            end;

            trigger OnAfterPreDataItem()
            begin
                Clear(AmountExcl_VAT);
                Clear(AmountIncl_VAT);
                Clear(Vat_Amount);
                // Clear(QtyMonthList);
            end;

            trigger OnBeforePreDataItem()
            begin
                if (StartDate <> 0D) and (EndDate <> 0D) then
                    "Value Entry".SetRange("Posting Date", StartDate, EndDate)
                else
                    if StartDate <> 0D then
                        "Value Entry".SetFilter("Posting Date", Format(StartDate) + '..')
                    else
                        if EndDate <> 0D then
                            "Value Entry".SetFilter("Posting Date", '..' + Format(EndDate));


            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(Filters)
                {
                    field(Start_Date; StartDate)
                    {
                        Caption = 'Start Date';
                        Visible = true;
                        ToolTip = 'Specifies the date from which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                    field(End_Date; EndDate)
                    {
                        Caption = 'End Date';
                        Visible = true;
                        ToolTip = 'Specifies the End date till  which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Inventory - Vendor Purchases Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\InventoryVendorPurchasesCustom.rdl';
        }
    }

    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
        NoOfYears: Integer;
        NoOfMonths: Integer;
        i: Integer;
        TempDate: Date;
    begin
        Clear(TotalMonth);
        Clear(MonthHdr);
        Clear(TotalMonthQtyList);

        if (StartDate <> 0D) and (EndDate <> 0D) then begin
            NoOfYears := DATE2DMY(EndDate, 3) - DATE2DMY(StartDate, 3);
            NoOfMonths := DATE2DMY(EndDate, 2) - DATE2DMY(StartDate, 2);

            // Calculate total months difference (including years)
            TotalMonth := (NoOfYears * 12) + NoOfMonths + 1; // +1 to include start month

            if TotalMonth > 12 then
                Error('Please select a range of maximum 12 months.');

            // Fill MonthHdr with MM/YY
            TempDate := DMY2DATE(1, DATE2DMY(StartDate, 2), DATE2DMY(StartDate, 3));
            for i := 1 to TotalMonth do begin
                MonthHdr[i] := Format(DATE2DMY(TempDate, 2)) + '/' + Format(COPYSTR(Format(DATE2DMY(TempDate, 3)), 3, 2));
                TempDate := CalcDate('<1M>', TempDate); // Add one month
            end;
        end;

        //change the item category filter to include child categories
        ItemFilter2 := Item.GetFilter("Item Category Code");
        if ItemFilter2 <> '' then
            FilterWithChild := ReportHandler.CreateItemCategoryFilter(ItemFilter2).Substring(2);
    end;


    var
        Item_Ref: Text[20];
        Vat_Amount: Decimal;
        AmountExcl_VAT: Decimal;
        AmountIncl_VAT: Decimal;
        ProcessedLines: Dictionary of [Text, Boolean];
        StartDate, EndDate : Date;
        TotalMonth: Integer;
        MonthHdr: array[12] of Text;
        QtyMonthList: array[12] of Decimal;
        TotalMonthQtyList: array[12] of Decimal;
        ItemCatCodeFilter: Text;
        FilterWithChild: Text;
        ItemFilter2: Text;
}