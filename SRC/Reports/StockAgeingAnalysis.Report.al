// ------------------------------------------------------------------------------------------------
// Copyright (c) Microsoft Corporation. All rights reserved.
// Licensed under the MIT License. See License.txt in the project root for license information.
// ------------------------------------------------------------------------------------------------
// namespace Microsoft.Inventory.Reports;

// using Microsoft.Inventory.Item;
// using Microsoft.Inventory.Ledger;
// using System.Utilities;

report 50135 "Stock Ageing Analysis"
{
    DefaultLayout = RDLC;
    RDLCLayout = 'SRC\Report Layout\Stock Aging Analysis.rdl';
    Caption = 'Stock Ageing Analysis';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    dataset
    {
        dataitem(Item; Item)
        {
            DataItemTableView = sorting("No.") where(Type = const(Inventory));
            RequestFilterFields = "No.", "Location Filter";

            column(TodayFormatted; Format(Today, 0, 4))
            {
            }
            column(CompanyName; COMPANYPROPERTY.DisplayName())
            {
            }
            column(ItemTableCaptItemFilter; TableCaption + ': ' + ItemFilter)
            {
            }
            column(ItemFilter; ItemFilter)
            {
            }
            column(StartDate;StartDate){}
            column(EndDate; EndDate)
            {
            }
            column(PeriodStartDate11; '0'){}
            column(PeriodStartDate2; slablist[1]) { }
            column(PeriodStartDate21; slablist[1] + 1)
            {
            }
            column(PeriodStartDate3; slablist[2])
            {
            }
            column(PeriodStartDate31; slablist[2] + 1)
            {
            }
            column(PeriodStartDate4; slablist[3])
            {
            }
            column(PeriodStartDate41; slablist[3] + 1)
            {
            }
            column(PeriodStartDate5; slablist[4])
            {
            }
            column(PeriodStartDate51; slablist[4] + 1)
            {
            }
            column(PeriodStartDate6; slablist[5])
            {
            }
            column(PeriodStartDate61; slablist[5] + 1)
            {
            }
            column(PeriodStartDate7; slablist[6])
            {
            }
            column(PeriodStartDate71; slablist[7])
            {
            }
            column(PrintLine; PrintLine)
            {
            }
            column(InvtValueRTC1; InvtValueRTC[1])
            {
            }
            column(InvtValueRTC2; InvtValueRTC[2])
            {
            }
            column(InvtValueRTC5; InvtValueRTC[5])
            {
            }
            column(InvtValueRTC4; InvtValueRTC[4])
            {
            }
            column(InvtValueRTC3; InvtValueRTC[3])
            {
            }
            column(InvtValueRTC6; InvtValueRTC[6])
            {
            }
            column(InvtValueRTC7; InvtValueRTC[7])
            {
            }
            column(TotalInvtValueRTC; TotalInvtValueRTC)
            {
            }
            column(InvtValue1_Item; InvtValue[1])
            {
                AutoFormatType = 1;
            }
            column(InvtValue2_Item; InvtValue[2])
            {
                AutoFormatType = 1;
            }
            column(InvtValue3_Item; InvtValue[3])
            {
                AutoFormatType = 1;
            }
            column(InvtValue4_Item; InvtValue[4])
            {
                AutoFormatType = 1;
            }
            column(InvtValue5_Item; InvtValue[5])
            {
                AutoFormatType = 1;
            }
            column(InvtValue6_Item; InvtValue[6])
            {
                AutoFormatType = 1;
            }
            column(InvtValue7_Item; InvtValue[7])
            {
                AutoFormatType = 1;
            }
            column(TotalInvtValue_Item; TotalInvtValue_Item)
            {
                AutoFormatType = 1;
            }
            column(TotalInvtQty_Item; TotalInvtQty_Item)
            {
                AutoFormatType = 1;
            }
            column(ItemAgeCompositionValueCaption; ItemAgeCompositionValueCaptionLbl)
            {
            }
            column(CurrReportPageNoCaption; CurrReportPageNoCaptionLbl)
            {
            }
            column(AfterCaption; AfterCaptionLbl)
            {
            }
            column(BeforeCaption; BeforeCaptionLbl)
            {
            }
            column(InventoryValueCaption; InventoryValueCaptionLbl)
            {
            }
            column(ItemDescriptionCaption; ItemDescriptionCaptionLbl)
            {
            }
            column(ItemNoCaption; ItemNoCaptionLbl)
            {
            }
            column(TotalCaption; TotalCaptionLbl)
            {
            }
            column(Item_Reference_Number; "Item Reference Number") { }
            dataitem("Item Ledger Entry"; "Item Ledger Entry")
            {
                DataItemLink = "Item No." = field("No."), "Location Code" = field("Location Filter"), "Variant Code" = field("Variant Filter"), "Global Dimension 1 Code" = field("Global Dimension 1 Filter"), "Global Dimension 2 Code" = field("Global Dimension 2 Filter");
                DataItemTableView = sorting("Item No.", Open) where(Open = const(true));

                trigger OnAfterGetRecord()
                begin
                    if "Remaining Quantity" = 0 then
                        CurrReport.Skip();
                    PrintLine := true;
                    CalcRemainingQty();
                    RemainingQty += TotalInvtQty;

                    if Item."Costing Method" = Item."Costing Method"::Average then begin
                        InvtValue[i] += AverageCost[i] * InvtQty[i];
                        InvtValueRTC[i] += AverageCost[i] * InvtQty[i];
                    end else begin
                        CalcUnitCost();
                        TotalInvtValue_Item += UnitCost * Abs(TotalInvtQty);
                        InvtValue[i] += UnitCost * Abs(InvtQty[i]);

                        TotalInvtValueRTC += UnitCost * Abs(TotalInvtQty);
                        InvtValueRTC[i] += UnitCost * Abs(InvtQty[i]);
                    end;
                end;

                trigger OnPostDataItem()
                var
                    AvgCostCurr: Decimal;
                begin
                    if Item."Costing Method" = Item."Costing Method"::Average then begin
                        AvgCostCurr := CalculateAverageCost(EndDate);
                        TotalInvtValue_Item := AvgCostCurr * RemainingQty;
                        TotalInvtValueRTC += TotalInvtValue_Item;
                    end;
                end;

                trigger OnPreDataItem()
                begin
                    TotalInvtValue_Item := 0;
                    TotalInvtQty_Item := 0;
                    for i := 1 to 7 do
                        InvtValue[i] := 0;
                    for i := 1 to 7 do
                        InvtQty_ILE[i] := 0;
                    RemainingQty := 0;
                end;
            }
            dataitem("Integer"; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(TotalInvtValue_ItemLedgEntry; TotalInvtValue_Item)
                {
                    AutoFormatType = 1;
                }
                column(TotalInvtQty_ItemLedgEntry; TotalInvtQty_Item)
                {
                    AutoFormatType = 1;
                }
                column(InvtValue7_ItemLedgEntry; InvtValue[7])
                {
                    AutoFormatType = 1;
                }
                column(InvtValue6_ItemLedgEntry; InvtValue[6])
                {
                    AutoFormatType = 1;
                }
                column(InvtValue5_ItemLedgEntry; InvtValue[5])
                {
                    AutoFormatType = 1;
                }
                column(InvtValue4_ItemLedgEntry; InvtValue[4])
                {
                    AutoFormatType = 1;
                }
                column(InvtValue3_ItemLedgEntry; InvtValue[3])
                {
                    AutoFormatType = 1;
                }
                column(InvtValue2_ItemLedgEntry; InvtValue[2])
                {
                    AutoFormatType = 1;
                }
                column(InvtValue1_ItemLedgEntry; InvtValue[1])
                {
                    AutoFormatType = 1;
                }
                column(InvQty7; InvtQty_ILE[7])
                {
                    AutoFormatType = 1;
                }
                column(InvQty6; InvtQty_ILE[6])
                {
                    AutoFormatType = 1;
                }
                column(InvQty5; InvtQty_ILE[5])
                {
                    AutoFormatType = 1;
                }
                column(InvQty4; InvtQty_ILE[4])
                {
                    AutoFormatType = 1;
                }
                column(InvQty3; InvtQty_ILE[3])
                {
                    AutoFormatType = 1;
                }
                column(InvQty2; InvtQty_ILE[2])
                {
                    AutoFormatType = 1;
                }
                column(InvQty1; InvtQty_ILE[1])
                {
                    AutoFormatType = 1;
                }

                column(Description_Item; Item.Description)
                {
                }
                column(No_Item; Item."No.")
                {
                }
            }

            trigger OnAfterGetRecord()
            begin
                if "Costing Method" = "Costing Method"::Average then begin
                    for i := 2 to 7 do
                        AverageCost[i] := CalculateAverageCost(PeriodStartDate[i + 1]);
                    AverageCost[1] := CalculateAverageCost(PeriodStartDate[2]);
                end;

                PrintLine := false;
            end;

            trigger OnPreDataItem()
            begin
                Clear(InvtValue);
                Clear(InvtQty_ILE);
                Clear(TotalInvtValue_Item);
                Clear(TotalInvtQty_Item);
            end;
        }
    }

    requestpage
    {
        AboutTitle = 'About Item Ageing';
        AboutText = 'Review the age of stock in your warehouse to determine obsolescence and identify slow moving inventory. View your open inventory value split across 7 aging buckets based on the period length and ending date. Filter the report by Location to determine the age of Inventory by warehouse.';
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Filters)
                {
                    field(StartDate; StartDate)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the start date of the report.';
                        ShowMandatory = true;
                    }
                    field(EndDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date of the report';
                    }
                    field(Slab1; SlabList[1])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 1';
                        ToolTip = 'Slab 1';
                    }
                    field(Slab2; SlabList[2])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 2';
                        ToolTip = 'Slab 2';
                    }
                    field(Slab3; SlabList[3])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 3';
                        ToolTip = 'Slab 3';
                    }
                    field(Slab4; SlabList[4])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 4';
                        ToolTip = 'Slab 4';
                    }
                    field(Slab5; SlabList[5])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 5';
                        ToolTip = 'Slab 5';
                    }
                    field(Slab6; SlabList[6])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 6';
                        ToolTip = 'Slab 6';
                    }
                    field(Slab7; SlabList[7])
                    {
                        ApplicationArea = All;
                        Caption = 'Slab 7';
                        ToolTip = 'Slab 7';
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnOpenPage()
        begin
            SlabList[1] := 30;
            SlabList[2] := 60;
            SlabList[3] := 90;
            SlabList[4] := 120;
            SlabList[5] := 150;
            SlabList[6] := 180;
            SlabList[7] := 360;

            if EndDate = 0D then
                EndDate := CalcDate('<CM>', WorkDate());
            PeriodStartDate[7] := EndDate;
            StartDate := CalcDate('<-CY>', Today);

            if PeriodStartDate[7] = 0D then
                PeriodStartDate[7] := CalcDate('<CM>', WorkDate());
            if Format(PeriodLength) = '' then
                Evaluate(PeriodLength, '<1M>');
        end;
        
    }

    labels
    {
    }

    trigger OnPreReport()
    var
        NegPeriodLength: DateFormula;
        j: Integer;
    begin
        ItemFilter := Item.GetFilters();

        PeriodStartDate[8] := DMY2Date(31, 12, 9999);
        // Evaluate(NegPeriodLength, StrSubstNo('-%1', Format(PeriodLength)));
        // for i := 1 to 5 do
        // PeriodStartDate[7 - i] := CalcDate(NegPeriodLength, PeriodStartDate[8 - i]);

        // PeriodStartDate[1] := StartDate;
        // PeriodStartDate[2] := StartDate + SlabList[1] - 1;
        // PeriodStartDate[3] := StartDate + SlabList[2] - 1;
        // PeriodStartDate[4] := StartDate + SlabList[3] - 1;
        // PeriodStartDate[5] := StartDate + SlabList[4] - 1;
        // PeriodStartDate[6] := StartDate + SlabList[5] - 1;
        // PeriodStartDate[7] := StartDate + SlabList[6] - 1;

        for i := 1 to 8 do begin
            if i = 1 then
                PeriodStartDate[i] := StartDate
            else
                PeriodStartDate[i] := StartDate + SlabList[i - 1] - 1;

            // If calculated period start exceeds EndDate, clear remaining
            if PeriodStartDate[i] > EndDate then begin
                PeriodStartDate[i] := 0D; // blank date
                for j := i + 1 to 8 do
                    PeriodStartDate[j] := 0D; // clear rest
                exit;
            end;
        end;

    end;

    var
        PeriodLength: DateFormula;
        StartDate: Date;
        EndDate: Date;
        ItemFilter: Text;
        InvtValue: array[8] of Decimal;
        InvtQty_ILE: array[8] of Decimal;
        InvtValueRTC: array[8] of Decimal;
        InvtQty: array[8] of Decimal;
        UnitCost: Decimal;
        PeriodStartDate: array[8] of Date;
        SlabList: array[8] of Integer;
        i: Integer;
        TotalInvtValue_Item: Decimal;
        TotalInvtQty_Item: Decimal;
        TotalInvtValueRTC: Decimal;
        TotalInvtQty: Decimal;
        PrintLine: Boolean;
        AverageCost: array[7] of Decimal;

#pragma warning disable AA0074
        Text002: Label 'Enter the ending date';
#pragma warning restore AA0074
        ItemAgeCompositionValueCaptionLbl: Label 'Item Age Composition - Value';
        CurrReportPageNoCaptionLbl: Label 'Page';
        AfterCaptionLbl: Label 'After...';
        BeforeCaptionLbl: Label '...Before';
        InventoryValueCaptionLbl: Label 'Inventory Value';
        ItemDescriptionCaptionLbl: Label 'Description';
        ItemNoCaptionLbl: Label 'Item No.';
        TotalCaptionLbl: Label 'Total';
        RemainingQty: Decimal;

    // dsf: Report "Item Age Composition - Qty."
    // dsf: Report "Item Age Composition - Value"

    local procedure CalcRemainingQty()
    begin
        for i := 1 to 7 do
            InvtQty[i] := 0;

        TotalInvtQty := "Item Ledger Entry"."Remaining Quantity";
        for i := 1 to 7 do
            if ("Item Ledger Entry"."Posting Date" > PeriodStartDate[i]) and
               ("Item Ledger Entry"."Posting Date" <= PeriodStartDate[i + 1])
            then
                if "Item Ledger Entry"."Remaining Quantity" <> 0 then begin
                    InvtQty[i] := "Item Ledger Entry"."Remaining Quantity";
                    InvtQty_ILE[i] += InvtQty[i];
                    TotalInvtQty_Item += InvtQty[i];
                    exit;
                end;
    end;

    local procedure CalcUnitCost()
    var
        ValueEntry: Record "Value Entry";
    begin
        ValueEntry.SetRange("Item Ledger Entry No.", "Item Ledger Entry"."Entry No.");
        UnitCost := 0;

        if ValueEntry.Find('-') then
            repeat
                if ValueEntry."Partial Revaluation" then
                    SumUnitCost(UnitCost, ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Expected)", ValueEntry."Valued Quantity")
                else
                    SumUnitCost(UnitCost, ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Expected)", "Item Ledger Entry".Quantity);
            until ValueEntry.Next() = 0;
    end;

    local procedure CalculateAverageCost(EndDate: Date): Decimal
    var
        ValueEntry: Record "Value Entry";
        ItemLedgerEntry: Record "Item Ledger Entry";
        Amount: Decimal;
    begin
        ValueEntry.SetRange("Item No.", Item."No.");
        ValueEntry.SetRange("Valuation Date", 0D, EndDate);
        ValueEntry.SetFilter("Location Code", Item.GetFilter("Location Filter"));
        ValueEntry.SetFilter("Variant Code", Item.GetFilter("Variant Filter"));
        ValueEntry.CalcSums("Cost Amount (Actual)", "Cost Amount (Expected)");
        Amount := ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Expected)";
        if Amount = 0 then
            exit(0);

        ItemLedgerEntry.SetRange("Item No.", Item."No.");
        ItemLedgerEntry.SetRange("Posting Date", 0D, EndDate);
        ItemLedgerEntry.SetFilter("Location Code", Item.GetFilter("Location Filter"));
        ItemLedgerEntry.SetFilter("Variant Code", Item.GetFilter("Variant Filter"));
        ItemLedgerEntry.SetRange(Open, true);
        ItemLedgerEntry.CalcSums("Remaining Quantity");
        if ItemLedgerEntry."Remaining Quantity" = 0 then
            exit(0);

        exit(Amount / ItemLedgerEntry."Remaining Quantity");
    end;

    local procedure SumUnitCost(var UnitCost: Decimal; CostAmount: Decimal; Quantity: Decimal)
    begin
        UnitCost := UnitCost + CostAmount / Abs(Quantity);
    end;

    procedure InitializeRequest(NewEndingDate: Date; NewPeriodLength: DateFormula)
    begin
        PeriodStartDate[7] := NewEndingDate;
        PeriodLength := NewPeriodLength;
    end;
}

