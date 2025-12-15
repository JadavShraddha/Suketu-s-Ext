// report 50112 "Customer Master Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Customer Master Report Layout";
    

//     dataset
//     {
//         dataitem(Customer; Customer)
//         {
//             DataItemTableView = sorting("No.");
//             RequestFilterFields = "No.", "Credit Limit (LCY)", "Payment Terms Code", "Country/Region Code";

//             column(No_; "No.") { }
//             column(Name; Name) { }
//             column(Contact; Contact) { }
//             column(Primary_Contact_No_; "Primary Contact No.") { }
//             column(E_Mail; "E-Mail") { }
//             column(Credit_Limit__LCY_; "Credit Limit (LCY)") { }
//             column(Payment_Terms_Code; "Payment Terms Code") { }
//             column(VAT_Registration_No_; "VAT Registration No.") { }
//             column(Address; Address) { }
//             column(Address_2; "Address 2") { }
//             column(City; City) { }
//             column(County; County) { }
//             column(DelieryAddress; Address) { }
//             column(SalespersonName; SalespersonName) { }
//             column(RowNo; RowNo) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }

//             trigger OnPreDataItem()
//             begin
//                 RowNo := 0;
//             end;

//             trigger OnAfterGetRecord()
//             var
//                 SalesPerson: Record "Salesperson/Purchaser";
//             begin
//                 RowNo += 1;

//                 if SalesPerson.Get("Salesperson Code") then
//                     SalespersonName := SalesPerson.Name
//                 else
//                     SalespersonName := '';
//             end;
//         }
//     }

//     requestpage
//     {
//         SaveValues = true;
//     }

//     rendering
//     {
//         layout("Customer Master Report Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Customer Master Report(RDLC).rdl';
//         }
//     }
//     var
//         RowNo: Integer;
//         ReportTxt: Label 'Customer Master';
//         SalespersonName: Text;
// }