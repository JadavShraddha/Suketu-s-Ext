// report 50139 "Stock Transfer"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Stock Transfer Report Layout";

//     dataset
//     {
//         dataitem("Item Ledger Entry"; "Item Ledger Entry")
//         {
//             RequestFilterFields = "Item No.", "Posting Date", "Order Type";
//             DataItemTableView = sorting("Order Type", "Order No.");

//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(RowNo; RowNo) { }
//             column(Status; Status) { }
//             column(EntryNo; "Item Ledger Entry"."Entry No.") { }
//             column(Order_No_; "Order No.") { }
//             column(PostingDateFilter; PostingDateFilter) { }
//             column(LocationFilter; LocationFilterList) { }

//             //Shipment
//             column(Shipment_Doc; Shipment_Doc) { }
//             column(From_Date; From_Date) { }
//             column(From_Loc; From_Loc) { }
//             column(From_Item_No; FromItemNo) { }
//             column(From_Item_Ref; From_Item_Ref) { }
//             column(From_Item_Dec; From_Item_Dec) { }
//             column(From_Qty; From_Qty) { }
//             column(FromSerialNo; FromSerialNo) { }
//             column(From_Stock_Value; From_Stock_Value) { }

//             //Receipt
//             column(Receipt_Doc_No; Receipt_Doc_No) { }
//             column(To_Date; To_Date) { }
//             column(To_Loc; To_Loc) { }
//             column(To_Item_No; ToItemNo) { }
//             column(To_Item_Ref; To_Item_Ref) { }
//             column(To_Item_Dec; To_Item_Dec) { }
//             column(To_Qty; To_Qty) { }
//             column(ToSerialNo; ToSerialNo) { }
//             column(To_Stock_Value; To_Stock_Value) { }
//             trigger OnAfterGetRecord()
//             var
//                 Location: Record Location;
//                 Item: Record Item;
//                 TransferLines: Record "Transfer Line";
//                 TransferShipment: Record "Transfer Shipment Line";
//                 TransferReceipt: Record "Transfer Receipt Line";
//                 ItemLedEntry: Record "Item Ledger Entry";
//                 TransferOrder: Record "Transfer Header";
//                 Loc: Text;
//             begin
//                 Clear(FromSerialNo);
//                 Clear(ToSerialNo);
//                 Clear(From_Loc);
//                 Clear(To_Loc);
//                 Clear(Shipment_Doc);
//                 Clear(Receipt_Doc_No);
//                 Clear(FromItemNo);
//                 Clear(ToItemNo);
//                 Clear(From_Item_Ref);
//                 Clear(To_Item_Ref);
//                 Clear(From_Item_Dec);
//                 Clear(To_Item_Dec);
//                 Clear(From_Stock_Value);
//                 Clear(To_Stock_Value);

//                 "Item Ledger Entry".CalcFields("Cost Amount (Actual)");

//                 if Location.Get("Item Ledger Entry"."Location Code") and (Location."Use As In-Transit" = true) then
//                     CurrReport.Skip();

//                 if TransferOrder.Get("Item Ledger Entry"."Order No.") then
//                     Status := Status::Partial
//                 else
//                     Status := Status::Closed;

//                 Loc := "Item Ledger Entry"."Location Code";

//                 if "Item Ledger Entry"."Document Type" = "Item Ledger Entry"."Document Type"::"Transfer Shipment" then begin
//                     FromSerialNo := "Item Ledger Entry"."Serial No.";
//                     From_Loc := "Item Ledger Entry"."Location Code";
//                     Shipment_Doc := "Item Ledger Entry"."Document No.";
//                     FromItemNo := "Item Ledger Entry"."Item No.";
//                     From_Date := "Item Ledger Entry"."Posting Date";
//                     From_Stock_Value := "Item Ledger Entry"."Cost Amount (Actual)";

//                     if Item.Get("Item Ledger Entry"."Item No.") then begin
//                         From_Item_Ref := Item."Item Reference Number";
//                         From_Item_Dec := Item.Description;
//                     end;

//                     if TransferShipment.Get("Item Ledger Entry"."Document No.", "Item Ledger Entry"."Document Line No.") then
//                         From_Qty := TransferShipment.Quantity;
//                 end

//                 else if "Item Ledger Entry"."Document Type" = "Item Ledger Entry"."Document Type"::"Transfer Receipt" then begin
//                     ToSerialNo := "Item Ledger Entry"."Serial No.";
//                     To_Loc := "Item Ledger Entry"."Location Code";
//                     Receipt_Doc_No := "Item Ledger Entry"."Document No.";
//                     ToItemNo := "Item Ledger Entry"."Item No.";
//                     To_Date := "Item Ledger Entry"."Posting Date";
//                     To_Stock_Value := "Item Ledger Entry"."Cost Amount (Actual)";

//                     if Item.Get("Item Ledger Entry"."Item No.") then begin
//                         To_Item_Ref := Item."Item Reference Number";
//                         To_Item_Dec := Item.Description;
//                         To_Stock_Value := "Item Ledger Entry"."Cost Amount (Actual)";
//                     end;

//                     if TransferReceipt.Get("Item Ledger Entry"."Document No.", "Item Ledger Entry"."Document Line No.") then
//                         To_Qty := TransferReceipt.Quantity;
//                 end

//                 else begin
//                     if "Item Ledger Entry".Quantity < 0 then begin
//                         FromSerialNo := "Item Ledger Entry"."Serial No.";
//                         From_Loc := "Item Ledger Entry"."Location Code";
//                         Shipment_Doc := "Item Ledger Entry"."Document No.";
//                         FromItemNo := "Item Ledger Entry"."Item No.";
//                         From_Date := "Item Ledger Entry"."Posting Date";
//                         From_Stock_Value := "Item Ledger Entry"."Cost Amount (Actual)";

//                         if Item.Get("Item Ledger Entry"."Item No.") then begin
//                             From_Item_Ref := Item."Item Reference Number";
//                             From_Item_Dec := Item.Description;
//                         end;
//                         From_Qty := "Item Ledger Entry".Quantity;
//                         // if TransferShipment.Get("Item Ledger Entry"."Document No.", "Item Ledger Entry"."Document Line No.") then
//                         //     From_Qty := TransferShipment.Quantity;
//                     end
//                     else begin
//                         ToSerialNo := "Item Ledger Entry"."Serial No.";
//                         To_Loc := "Item Ledger Entry"."Location Code";
//                         Receipt_Doc_No := "Item Ledger Entry"."Document No.";
//                         ToItemNo := "Item Ledger Entry"."Item No.";
//                         To_Date := "Item Ledger Entry"."Posting Date";
//                         To_Stock_Value := "Item Ledger Entry"."Cost Amount (Actual)";

//                         if Item.Get("Item Ledger Entry"."Item No.") then begin
//                             To_Item_Ref := Item."Item Reference Number";
//                             To_Item_Dec := Item.Description;
//                             To_Stock_Value := "Item Ledger Entry"."Cost Amount (Actual)";
//                         end;

//                         // if TransferReceipt.Get("Item Ledger Entry"."Document No.", "Item Ledger Entry"."Document Line No.") then
//                         //     To_Qty := TransferReceipt.Quantity;
//                         To_Qty := "Item Ledger Entry".Quantity;
//                     end;
//                 end;
//             end;

//             trigger OnPreDataItem()
//             begin
//                 RowNo := 0;
//                 "Item Ledger Entry".SetRange("Entry Type", "Item Ledger Entry"."Entry Type"::Transfer);
//                 "Item Ledger Entry".SetFilter("Serial No.", '<>%1', '');
//                 // "Item Ledger Entry".SetRange("Order Type", "Item Ledger Entry"."Order Type"::Transfer);
//                 "Item Ledger Entry".SetAscending("Entry No.", true);
//                 // if LocationFilter <> '' then
//                 // "Item Ledger Entry".
//                 PostingDateFilter := "Item Ledger Entry".GetFilter("Posting Date");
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
//                 group(LocationFilters)
//                 {
//                     Caption = 'Location Filter';

//                     field(LocationFilter; LocationFilter)
//                     {
//                         Caption = 'Location Filter';
//                         ToolTip = 'Location Filter';
//                         ApplicationArea = All;
//                         TableRelation = Location.Code;
//                     }
//                 }
//             }
//         }
//     }

//     rendering
//     {
//         layout("Stock Transfer Report Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Stock Transfer(RDLC) Copy.rdl';
//         }
//     }

//     trigger OnPreReport()
//     var
//         Location: Record Location;
//     begin
//         if LocationFilter <> '' then
//             Location.SetFilter(Code, LocationFilter);
//         if Location.FindSet() then
//             repeat
//                 LocationFilterList += '|' + Location.Code;
//             until Location.Next() = 0;
//     end;

//     var
//         Shipment_Doc: Code[20];
//         Receipt_Doc_No: Code[20];
//         From_Date, To_Date : Date;
//         From_Loc, To_Loc : Code[10];
//         ToItemNo, FromItemNo : Code[20];
//         From_Qty, To_Qty : Integer;
//         To_Item_Ref, From_Item_Ref : Code[20];
//         To_Item_Dec, From_Item_Dec : Text;
//         ToSerialNo, FromSerialNo : Code[50];
//         To_Stock_Value, From_Stock_Value : decimal;
//         Status: Option Partial,Closed;
//         ReportTxt: Label 'Stock Transfer';
//         RowNo: Integer;
//         LocationFilter: Text[50];
//         PostingDateFilter: Text;
//         LocationFilterList: Text;
// }