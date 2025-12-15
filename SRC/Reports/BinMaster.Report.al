// report 50124 "Bin Master"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Bin Master Layout";

//     dataset
//     {
//         dataitem(Bin; Bin)
//         {
//             column(Location_Code; "Location Code") { }
//             column(Code; Code) { }
//             column(Bin_Name; Description) { }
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
//         layout("Bin Master Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Bin Master.rdl';
//         }
//     }

//     var
//         ReportTxt: Label 'Bin Master';
//         RowNo: Integer;
// }