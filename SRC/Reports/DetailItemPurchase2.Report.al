// report 50140 "Detail Item Purchase 2"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = LayoutName;

//     dataset
//     {
//         dataitem(Item; Item)
//         {
//             column(No_; "No.") { }
//             column(Description; Description) { }
//             column(Base_Unit_of_Measure; "Base Unit of Measure") { }
//             column(Item_Category_Code; "Item Category Code") { }
//             column(Inventory; Inventory) { }

//             dataitem("Purch. Inv. Line"; "Purch. Inv. Line")
//             {
//                 column(Document_No; "Document No.") { }
//                 column(Line_No; "Line No.") { }
//                 column(Quantity; Quantity) { }
//                 column(Direct_Unit_Cost; "Direct Unit Cost") { }
//                 column(Line_Amount; "Line Amount") { }
//                 column(Expected_Receipt_Date; "Expected Receipt Date") { }

//                 trigger OnPreDataItem()
//                 begin
//                     "Purch. Inv. Line".SetRange(Type, "Purch. Inv. Line".Type::Item);
//                     "Purch. Inv. Line".SetRange("No.", Item."No.");
//                 end;
//             }
//         }
//     }

//     requestpage
//     {
//         AboutTitle = 'Teaching tip title';
//         AboutText = 'Teaching tip content';
//         layout
//         {
//             area(Content)
//             {
//                 group(GroupName)
//                 {
//                     field(Name; SourceExpression)
//                     {

//                     }
//                 }
//             }
//         }

//         actions
//         {
//             area(processing)
//             {
//                 action(LayoutName)
//                 {

//                 }
//             }
//         }
//     }

//     rendering
//     {
//         layout(LayoutName)
//         {
//             Type = Excel;
//             LayoutFile = 'mySpreadsheet.xlsx';
//         }
//     }

//     var
//         myInt: Integer;
// }