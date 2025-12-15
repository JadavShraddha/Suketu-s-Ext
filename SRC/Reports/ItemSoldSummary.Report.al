// report 50106 "Item Sold Summary"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Item Sold Summary(RDLC)";

//     dataset
//     {
//         dataitem(Item; Item)
//         {
//             column(No_; "No.") { }
//             column(Item_Category_Code; "Item Category Code") { }
//             column(Description; Description) { }
//             column(Base_Unit_of_Measure; "Base Unit of Measure") { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(RowNo; RowNo) { }
//             column(SDate; SDate) { }
//             column(EDate; EDate) { }
//             column(TotalQuantity; TotalQuantity) { }
//             column(Net_Sales; Net_Sales) { }
//             column(COGS; COGS) { }
//             column(Item_Reference_Number; "Item Reference Number") { }
//             column(Item_Group; Item_Group) { }
//             column(ReportTxt; ReportTxt) { }
//             trigger OnAfterGetRecord()
//             var
//                 ValueEntry: Record "Value Entry";
//                 ItemCat: Record "Item Category";

//                 // dsf: Report "Inventory - Customer Sales"
//             begin
//                 TotalQuantity := 0;
//                 Net_Sales := 0;
//                 COGS := 0;

//                 Clear(Item_Group);
//                 if (Item."Item Category Code" <> '') and (ItemCat.Get(Item."Item Category Code")) then
//                     Item_Group := ItemCat."Parent Category";

//                 if (SDate <> 0D) and (EDate <> 0D) then
//                     ValueEntry.SetRange("Posting Date", SDate, EDate)
//                 else
//                     if SDate <> 0D then
//                         ValueEntry.SetFilter("Posting Date", Format(SDate) + '..')
//                     else
//                         if EDate <> 0D then
//                             ValueEntry.SetFilter("Posting Date", '..' + Format(EDate));

//                 ValueEntry.SetFilter("Item Ledger Entry Type", Format(ValueEntry."Item Ledger Entry Type"::Sale));
//                 ValueEntry.SetFilter("Item No.", "No.");
//                 if ValueEntry.FindSet() then begin
//                     RowNo += 1;
//                     repeat
//                         TotalQuantity += ValueEntry."Invoiced Quantity";
//                         Net_Sales += ValueEntry."Sales Amount (Actual)";
//                         COGS += ValueEntry."Cost Amount (Actual)";
//                     until ValueEntry.Next() = 0;
//                 end
//                 else
//                     CurrReport.Skip();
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
//                         ApplicationArea = All;
//                         Visible = true;
//                         ToolTip = 'Specifies the date from which the report or batch job processes information.';
//                         ShowMandatory = true;
//                     }
//                     field(EndDate; EDate)
//                     {
//                         Caption = 'End Date';
//                         ApplicationArea = All;
//                         Visible = true;
//                         ToolTip = 'Specifies the End date till  which the report or batch job processes information.';
//                         ShowMandatory = true;
//                     }
//                 }
//             }
//         }
//     }

//     rendering
//     {
//         layout("Item Sold Summary(RDLC)")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Item Sold Summary(RDLC).rdl';
//         }
//     }
//     var
//         SDate: Date;
//         EDate: Date;
//         RowNo: Integer;
//         ReportTxt: Label 'Item Sold Summary';
//         TotalQuantity: Integer;
//         Net_Sales: Decimal;
//         COGS: Decimal;
//         Item_Group: Text[50];
// }