reportextension 50103 "Vendor List Ext" extends "Vendor - List"
{
    dataset
    {
        add(Vendor)
        {
            column(Contact_No_; "Primary Contact No.") { }
            column(Contact_Name; Contact) { }
            column(E_Mail; "E-Mail") { }
            column(Payment_Terms_Code; "Payment Terms Code") { }
            column(CR; CR) { }
            column(VAT; "VAT Registration No.") { }
            column(Balance; Balance) { }
            column(rowNo; rowNo) { }
            column(Gen__Bus__Posting_Group; "Gen. Bus. Posting Group") { }
            column(StartDate; StartDate) { }
            column(EndDate; EndDate) { }
        }

        modify(Vendor)
        {
            trigger OnAfterAfterGetRecord()
            begin
                rowNo += 1;
            end;

            trigger OnAfterPreDataItem()
            begin
                rowNo := 0;
            end;

            trigger OnBeforePreDataItem()
            begin
                if (StartDate <> 0D) and (EndDate <> 0D) then
                    Vendor.SetRange(SystemCreatedAt, CreateDateTime(StartDate, 0T), CreateDateTime(EndDate, 0T))
                else
                    if StartDate <> 0D then
                        Vendor.SetFilter(SystemCreatedAt, Format(StartDate) + '..')
                    else
                        if EndDate <> 0D then
                            Vendor.SetFilter(SystemCreatedAt, '..' + Format(EndDate));
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(DateFileter)
                {
                    Caption = 'Date Filter';
                    field(StartDate; StartDate)
                    {
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the start date for filtering vendors based on their "Last Date Modified".';
                        ApplicationArea = All;
                    }
                    field(EndDate; EndDate)
                    {
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for filtering vendors based on their "Last Date Modified".';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Vendor List Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Vendor - List Custom.rdl';
        }
    }

    var
        rowNo: Integer;
        StartDate, EndDate : Date;
}