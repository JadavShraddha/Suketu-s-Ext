report 50125 "Warehouse Master"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Warehouse Master Layout";

    dataset
    {
        dataitem(Location; Location)
        {
            RequestFilterFields = Code;
            column(Code; Code) { }
            column(Name; Name) { }
            column(Address; Address) { }
            column(RowNo; RowNo) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }

            trigger OnPreDataItem()
            begin
                RowNo := 0;
            end;

            trigger OnAfterGetRecord()
            begin
                RowNo += 1;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    rendering
    {
        layout("Warehouse Master Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Warehouse Master.rdl';
        }
    }

    var
        RowNo: Integer;
        ReportTxt: Label 'Warehouse Master';
}