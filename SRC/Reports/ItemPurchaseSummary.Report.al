// report 50109 "Item Purchase Summary"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Item Purchase Summary Report(RDLC)";
//     EnableHyperlinks = true;

//     dataset
//     {
//         dataitem(Item; Item)
//         {
//             RequestFilterFields = "No.", "Item Category Code";
//             column(No_; "No.") { }
//             column(Item_Category_Code; "Item Category Code") { }
//             column(Description; Description) { }
//             column(Base_Unit_of_Measure; "Base Unit of Measure") { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(RowNo; RowNo) { }
//             column(SDate; SDate) { }
//             column(EDate; EDate) { }
//             column(TotalQuantity; TotalQuantity) { }
//             column(VatAmount; VatAmount) { }
//             column(InvoiceAmount; InvoiceAmount) { }
//             column(Value; Value) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Total1; Total1) { }
//             trigger OnAfterGetRecord()
//             var
//                 PurchInvLine: Record "Purch. Inv. Line";
//             begin
//                 TotalQuantity := 0;
//                 Value := 0;
//                 VatAmount := 0;
//                 InvoiceAmount := 0;

//                 if (SDate <> 0D) and (EDate <> 0D) then
//                     PurchInvLine.SetRange("Posting Date", SDate, EDate)
//                 else
//                     if SDate <> 0D then
//                         PurchInvLine.SetFilter("Posting Date", Format(SDate) + '..')
//                     else
//                         if EDate <> 0D then
//                             PurchInvLine.SetFilter("Posting Date", '..' + Format(EDate));

//                 PurchInvLine.SetFilter(Type, Format(PurchInvLine.Type::Item));
//                 PurchInvLine.SetFilter("No.", "No.");
//                 if PurchInvLine.FindSet() then begin
//                     RowNo += 1;
//                     repeat
//                         TotalQuantity += PurchInvLine.Quantity;
//                         Value += PurchInvLine.Amount;
//                         // VatAmount += PurchInvLine."Amount Including VAT" - PurchInvLine.Amount;
//                         VatAmount += PurchInvLine."VAT %" * PurchInvLine.Amount / 100;
//                         InvoiceAmount += PurchInvLine."Amount Including VAT";
//                     until PurchInvLine.Next() = 0;
//                 end
//                 else
//                     CurrReport.Skip();

//                 Total1 += TotalQuantity;
//             end;

//             trigger OnPreDataItem()
//             begin
//                 RowNo := 0;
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
//                 group("Period Filter")
//                 {
//                     field(StartDate; SDate)
//                     {
//                         Caption = 'Start Date';
//                         Visible = true;
//                         ToolTip = 'Specifies the date from which the report or batch job processes information.';
//                         ShowMandatory = true;
//                         ApplicationArea = All;
//                     }
//                     field(EndDate; EDate)
//                     {
//                         Caption = 'End Date';
//                         Visible = true;
//                         ToolTip = 'Specifies the End date till  which the report or batch job processes information.';
//                         ShowMandatory = true;
//                         ApplicationArea = All;
//                     }
//                 }
//             }
//         }
//     }

//     rendering
//     {
//         layout("Item Purchase Summary Report(RDLC)")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Item Purchase Summary(RDLC).rdl';
//         }
//     }

//     var
//         SDate: Date;
//         EDate: Date;
//         RowNo: Integer;
//         ReportTxt: Label 'Item Purchase Summary';
//         VatAmount: Decimal;
//         InvoiceAmount: Decimal;
//         TotalQuantity: Integer;
//         Total1: Integer;
//         Value: Decimal;
// }