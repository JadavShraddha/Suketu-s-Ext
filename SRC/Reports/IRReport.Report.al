// report 50123 "IR Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "IR Report Layout";

//     dataset
//     {
//         dataitem("Purch. Inv. Header"; "Purch. Inv. Header")
//         {
//             column(IR_Number; "No.") { }
//             column(IR_Date; "Posting Date") { }
//             column(PO; "Order No.") { }
//             column(Invoice_Reference_No_; "Vendor Invoice No.") { }
//             column(Account_Code; "Buy-from Vendor No.") { }
//             column(Account_Name; "Buy-from Vendor Name") { }
//             column(Created_User_; UserId) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(RowNo; RowNo) { }
//             dataitem("Purch. Inv. Line"; "Purch. Inv. Line")
//             {
//                 DataItemLink = "Document No." = field("No.");
//                 column(IR_Quantity; Quantity) { }
//                 column(Rate_USD; "Line Amount") { }
//                 column(PO_LI; "Order Line No.") { }
//                 column(Item_Code_; "No.") { }
//                 column(Item_Name; Description) { }
//                 column(Line_No_; "Line No.") { }
//                 trigger OnPreDataItem()
//                 begin
//                     "Purch. Inv. Line".SetRange(Type, Type::Item);
//                 end;
//             }

//             trigger OnPreDataItem()
//             begin
//                 RowNo := 0;
//             end;

//             trigger OnAfterGetRecord()
//             var
//                 PurchInvLines: Record "Purch. Inv. Line";
//             begin
//                 PurchInvLines.SetRange("Document No.", "No.");
//                 PurchInvLines.SetRange(Type, PurchInvLines.Type::Item);
//                 if PurchInvLines.IsEmpty() then
//                     CurrReport.Skip();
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
//         layout("IR Report Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\IR Report.rdl';
//         }
//     }

//     var
//         ReportTxt: Label 'IR Report';
//         RowNo: Integer;
// }