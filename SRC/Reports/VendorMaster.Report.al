// report 50121 "Vendor Master"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultRenderingLayout = "Vendor Master Layout";

//     dataset
//     {
//         dataitem(Vendor; Vendor)
//         {
//             column(Vendor_Code_; "No.") { }
//             column(Vendor_Name_; Name) { }
//             column(Contact; Contact) { }
//             column(Primary_Contact_No_; "Primary Contact No.") { }
//             column(E_Mail; "E-Mail") { }
//             column(Balance; Balance) { }
//             column(Payment_Terms_Code; "Payment Terms Code") { }
//             column(VAT_Registration_No_; "VAT Registration No.") { }
//             column(Address; Address) { }
//             column(Address_2; "Address 2") { }
//             column(City; City) { }
//             column(Country_Region_Code; "Country/Region Code") { }
//             column(Created_User_; UserId) { }
//             column(ReportTxt; ReportTxt) { }
//             column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
//             column(RowNo; RowNo) { }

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
//         layout("Vendor Master Layout")
//         {
//             Type = RDLC;
//             LayoutFile = 'SRC\Report Layout\Vendor Master.rdl';
//         }
//     }

//     var
//         ReportTxt: Label 'Vendor Master';
//         RowNo: Integer;
// }