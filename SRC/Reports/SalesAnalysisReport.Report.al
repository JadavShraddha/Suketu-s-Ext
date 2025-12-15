// report 50114 "Sales Analysis Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Sales Analysis Report Layout";

//     dataset
//     {
//         dataitem("Sales Invoice Header"; "Sales Invoice Header")
//         {
//             column(No_; "No.") { }
//             column(Posting_Date; "Posting Date") { }
//             column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
//             column(Sell_to_Customer_Name; "Sell-to Customer Name") { }
//             column(Bill_to_Contact; "Bill-to Contact") { }
//             column(Payment_Method_Code; "Payment Method Code") { }
//             column(Salesperson_Code; "Salesperson Code") { }
//             column(Order_No_; "Order No.") { }
//             column(RowNo; RowNo) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             // column(ItemLEN; ItemLEN) { }
//             column(CreatedBy; UserName) { }

//             dataitem("Sales Invoice Line"; "Sales Invoice Line")
//             {
//                 DataItemLink = "Document No." = field("No.");

//                 column(Item_No_; "No.") { }
//                 column(Item_Name; Description) { }
//                 column(Quantity; Quantity) { }
//                 column(Unit_Cost; "Unit Cost") { }
//                 column(Line_Discount__; "Line Discount %") { }
//                 column(Line_Discount_Amount; "Line Discount Amount") { }
//                 column(Item_Reference_No_; "Item Reference No.") { }
//                 column(VAT__; "Amount Including VAT" - "Line Amount") { }
//                 column(Line_Amount; "Line Amount") { }
//                 column(COGS; COGS) { }

//                 trigger OnAfterGetRecord()
//                 var
//                     ValueEntries: Record "Value Entry";
//                 begin
//                     ValueEntries.SetRange("Document Type", ValueEntries."Document Type"::"Sales Invoice");
//                     ValueEntries.SetRange("Document No.", "Sales Invoice Line"."No.");
//                     ValueEntries.SetRange("Item No.", "No.");
//                     ValueEntries.SetRange("Document Line No.", "Line No.");
//                     if ValueEntries.FindSet() then
//                         COGS += ValueEntries."Cost Amount (Actual)";

//                 end;

//                 trigger OnPreDataItem()
//                 begin
//                     "Sales Invoice Line".SetFilter(Type, Format("Sales Invoice Line".Type::Item));
//                     Clear(COGS);
//                 end;
//             }

//             dataitem("Sales Shipment Header"; "Sales Shipment Header")
//             {
//                 // DataItemLink = "Order No." = field("Order No.");

//                 column(ShipmentNo; "No.") { }
//                 column(ItemLEN; ItemLEN) { }

//                 trigger OnAfterGetRecord()
//                 var
//                     ItemLedgerEntry: Record "Item Ledger Entry";
//                 begin
//                     ItemLedgerEntry.SetFilter("Document No.", "No.");
//                     if ItemLedgerEntry.FindFirst() then
//                         ItemLEN := ItemLedgerEntry."Entry No."
//                     else
//                         ItemLEN := 0;
//                 end;

//                 trigger OnPreDataItem()
//                 var
//                     SalesInvHdr: Record "Sales Invoice Header";
//                 begin
//                     if "Sales Invoice Line"."Order No." <> '' then
//                         "Sales Shipment Header".SetRange("Order No.", "Sales Invoice Line"."Order No.")
//                     else begin
//                         SalesInvHdr.SetRange("No.", "Sales Invoice Line"."Document No.");
//                         if SalesInvHdr.FindFirst() then
//                             "Sales Shipment Header".SetRange("Posting Description", SalesInvHdr."Posting Description")
//                     end;
//                 end;
//             }


//             trigger OnAfterGetRecord()
//             var
//                 User: Record User;
//             begin
//                 if User.Get(SystemCreatedBy) then
//                     UserName := User."Full Name";
//             end;
//         }
//     }

//     requestpage
//     {
//         SaveValues = true;
//     }

//     rendering
//     {
//         layout("Sales Analysis Report Layout")

//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Sales Analysis(RDLC).rdl';
//         }
//     }
//     var
//         RowNo: Integer;
//         ReportTxt: Label 'Sales Analysis';
//         ItemLEN: Integer;
//         UserName: Text[100];
//         COGS: Decimal;
// }