// report 50119 "Purchase Order Status Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "PO Status Layout";

//     dataset
//     {
//         dataitem("Purchase Header"; "Purchase Header")
//         {
//             column(No_; "No.") { }
//             column(Order_Date; "Order Date") { }
//             column(Created_User_; UserId) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(RowNo; RowNo) { }

//             dataitem("Purchase Line"; "Purchase Line")
//             {
//                 DataItemLink = "Document No." = field("No.");

//                 column(Item_No_; "No.") { }
//                 column(Buy_from_Vendor_No_; "Buy-from Vendor No.") { }
//                 column(Buy_from_Vendor_Name; "Buy-from Vendor Name") { }
//                 column(Item_Name; Description) { }
//                 column(PO_Qty; Quantity) { }
//                 column(Rate_USD; "Unit Cost") { }
//                 column(Amount; "Line Amount") { }
//                 column(Still_To_Gr_Qty; "Outstanding Quantity") { }
//                 column(Still_To_Gr_Amount; "Outstanding Amount") { }
//                 column(Qty__to_Invoice; Still_To_IR_Qty) { }
//                 column(Still_To_IR_Value; still_To_IR_Qty * "Unit Cost") { }
//                 column(LineNo; LineNo) { }

//                 trigger OnAfterGetRecord()
//                 begin
//                     //Reserved but not invoice
//                     Still_To_IR_Qty := Quantity - "Quantity Invoiced";
//                     LineNo += 1;
//                     RowNo += 1;
//                 end;

//                 trigger OnPreDataItem()
//                 begin
//                     LineNo := 0;
//                 end;
//             }

//             trigger OnAfterGetRecord()
//             var
//                 PurchLine: Record "Purchase Line";
//             begin
//                 // Increment RowNo if no lines are present
//                 PurchLine.SetFilter("Document Type", '%1', "Purchase Header"."Document Type"::Order);
//                 PurchLine.SetRange("Document No.", "Purchase Header"."No.");

//                 if PurchLine.IsEmpty() then
//                     RowNo += 1;
//             end;

//             trigger OnPreDataItem()
//             begin
//                 "Purchase Header".SetRange("Document Type", "Document Type"::Order);
//                 RowNo := 0;
//             end;
//         }
//     }

//     requestpage
//     {
//         SaveValues = true;
//     }

//     rendering
//     {
//         layout("PO Status Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\PO Status.rdl';
//         }
//     }

//     var
//         Still_To_IR_Qty: Integer;
//         LineNo: Integer;
//         ReportTxt: Label 'Purchase Order Status Report';
//         RowNo: Integer;
// }