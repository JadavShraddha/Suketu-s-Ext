#pragma warning disable AA0215
report 50126 "Physical Count Journal Report"
#pragma warning restore AA0215
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Physical Counting Journal";
    Caption = 'Physical Count Journal Report';

    dataset
    {
        dataitem(Integer; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(CompanyName; COMPANYPROPERTY.DisplayName())
            {
            }
            column(CurrReportPageNoCaption; CurrReportPageNoCaptionLbl)
            {

            }
            column(PhysCountJournalCaption; PhysCountJournalCaptionLbl)
            {

            }
            dataitem("Item Traceability Journal Line"; "Item Traceability Journal Line")
            {
                column(Document_No; "Document No") { }
                column(Posting_date; "Posting date") { }
                column(Adjustment_Type; "Adjustment Type") { }
                column(Apply; Apply) { }
                column(Applied; Applied) { }
                column(Item_No; "Item No") { }
                column(Description; Description) { }
                column(Phy_Location_Code; "Phy Location Code") { }
                column(Phy_Bin_Code; "Phy Bin Code") { }
                column(Sys_Location_Code; "Sys Location Code") { }
                column(Sys_Bin_Code; "Sys Bin Code") { }
                column(Lot_No_; "Lot No.") { }
                column(Phy_Serial_No; "Phy Serial No") { }
                column(Sys_Serial_No; "Sys Serial No") { }
                column(Phy_Quantity; "Phy Quantity") { }
                column(Sys_Quantity; "Sys Quantity") { }
                column(Unit_Cost; "Unit Cost") { }
                column(User_ID; "User ID") { }
                column(variance; "Phy Quantity" - "Sys Quantity") { }
                column(Variance_UnitCost; Variance_UnitCost) { }
                column(PositiveCost; PositiveCost) { }
                column(PositiveInv; PositiveInv) { }
                column(NegativeCost; NegativeCost) { }
                column(NegativeInv; NegativeInv) { }
                column(TransferCost; TransferCost) { }
                column(TransferInv; TransferInv) { }

                trigger OnPreDataItem()
                begin
                    "Item Traceability Journal Line".SetRange(Applied, false);
                    Clear(Variance_UnitCost);
                end;

                trigger OnAfterGetRecord()
                begin
                    case "Adjustment Type" of
                        "Adjustment Type"::NegativeAdjustment:
                            begin
                                // Variance_UnitCost -= "Unit Cost";
                                NegativeCost += ("Sys Quantity" - "Phy Quantity") * "Unit Cost";
                                NegativeInv += "Sys Quantity" - "Phy Quantity";
                            end;
                        "Adjustment Type"::PositiveAdjustment:
                            begin
                                // Variance_UnitCost += "Unit Cost";
                                PositiveCost += ("Phy Quantity" - "Sys Quantity") * "Unit Cost";
                                PositiveInv += "Phy Quantity" - "Sys Quantity";
                            end;
                        "Adjustment Type"::Transfer:
                            begin
                                // Variance_UnitCost := 0;
                                TransferCost += "Unit Cost";
                                TransferInv += "Phy Quantity";
                            end;
                    end;
                end;
            }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {

            }
        }
    }

    rendering
    {
        layout("Physical Counting Journal")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\PhysicalCountingJournalReport.rdl';
        }
    }
    var
        CurrReportPageNoCaptionLbl: Label 'Page';
        PhysCountJournalCaptionLbl: Label 'Phys. Count Journal';
        Variance_UnitCost: Decimal;
        PositiveInv: Integer;
        NegativeInv: Integer;
        TransferInv: Integer;
        PositiveCost: Decimal;
        NegativeCost: Decimal;
        TransferCost: Decimal;

}