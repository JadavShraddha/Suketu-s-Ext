// report 50111 "Item Master Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Item Master Report Layout";

//     dataset
//     {
//         dataitem(Item; Item)
//         {
//             DataItemTableView = sorting("No.");
//             RequestFilterFields = "No.";

//             column(No_; "No.") { }
//             column(Description; Description) { }
//             column(Item_Category_Code; "Item Category Code") { }
//             column(RowNo; RowNo) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }

//             trigger OnPreDataItem()
//             begin
//                 RowNo := 0;
//             end;

//             trigger OnAfterGetRecord()
//             begin
//                 RowNo += 1;
//             end;
//         }
//     }

//     requestpage
//     {
//         SaveValues = true;
//     }

//     rendering
//     {
//         layout("Item Master Report Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Item Master Report(RDLC).rdl';
//         }
//     }

//     var
//         RowNo: Integer;
//         ReportTxt: Label 'Item Master';
// }