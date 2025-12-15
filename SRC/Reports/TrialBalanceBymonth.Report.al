report 50107 "Trial Balance By month"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Trial Balance By month';
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
    }

    requestpage
    {
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        layout
        {
            area(Content)
            {
                group(Filters)
                {
                    field(sDate; startDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Enter the start date for the report.';
                        ShowMandatory = true;
                    }
                    field(EDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Enter the end date for the report.';
                        ShowMandatory = true;
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        if (startDate = 0D) or (EndDate = 0D) then
            Error('Enter Start Date and End Date.');

        SetHeader();
        CloseExcel();
    end;

    var
        Date: Record Date;
        TempExcelBuffer: Record "Excel Buffer" temporary;
        startDate, EndDate : Date;

    local procedure SetHeader()
    var
        DateFilter: Text;
    begin
        if (startDate <> 0D) and (EndDate <> 0D) then
            DateFilter := Format(startDate) + '..' + Format(EndDate)
        else
            if startDate <> 0D then
                DateFilter := Format(startDate) + '..'
            else
                if EndDate <> 0D then
                    DateFilter := '..' + Format(EndDate);

        Date.SetRange("Period Type", Date."Period Type"::Month);
        Date.SetRange("Period Start", CalcDate('<-CM>', startDate), CalcDate('<CM>', EndDate));

        TempExcelBuffer.Reset();
        TempExcelBuffer.DeleteAll();

        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Monthly Trial Balance Report', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('Date Filter: ', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn(DateFilter, false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Date);
        TempExcelBuffer.NewRow();
        TempExcelBuffer.NewRow();

        TempExcelBuffer.AddColumn('GL A/C#', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Account Name', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Acc Type', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);

        if Date.FindSet() then
            repeat
                TempExcelBuffer.AddColumn(Format(Date."Period Name") + ' ' + Format(Date."Period Start".Year), false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
            until Date.Next() = 0;
        TempExcelBuffer.AddColumn('Total', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);

        AddData();
        SetColWidth();

        TempExcelBuffer.CreateNewBook('Monthly Trial Balance Report');
        TempExcelBuffer.WriteSheet('Monthly Trial Balance Report', CompanyName, UserId);
    end;

    local procedure SetColWidth()
    begin
        TempExcelBuffer.SetColumnWidth('A', 8.43);
        TempExcelBuffer.SetColumnWidth('B', 39.71);
        TempExcelBuffer.SetColumnWidth('C', 17);
    end;

    local procedure AddData()
    var
        GLAcc: Record "G/L Account";
        GLEntries: Record "G/L Entry";
        Total: Decimal;
        GrandTotal: Decimal;
    begin
        TempExcelBuffer.NewRow();
        if GLAcc.FindSet() then
            repeat
                TempExcelBuffer.AddColumn(GLAcc."No.", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(PadStr('', GLAcc.Indentation * 2) + GLAcc.Name, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(GLAcc."Income/Balance", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                GrandTotal := 0;

                //Add Months wise Sum
                if Date.FindSet() then
                    repeat
                        GLEntries.Reset();
                        if (GLAcc."Account Type" = GLAcc."Account Type"::Total) or (GLAcc."Account Type" = GLAcc."Account Type"::"End-Total") then
                            GLEntries.SetFilter("G/L Account No.", GLAcc.Totaling)
                        else
                            GLEntries.SetFilter("G/L Account No.", GLAcc."No.");

                        if (Date."Period Start".Month = startDate.Month) and (Date."Period Start".Year = startDate.Year) then
                            GLEntries.SetRange("Posting Date", startDate, Date."Period End")
                        else
                            if (Date."Period End".Month = EndDate.Month) and (Date."Period End".Year = EndDate.Year) then
                                GLEntries.SetRange("Posting Date", Date."Period Start", EndDate)
                            else
                                GLEntries.SetRange("Posting Date", Date."Period Start", Date."Period End");

                        Total := 0;
                        if GLEntries.FindSet() then
                            repeat
                                Total += GLEntries.Amount;
                            until GLEntries.Next() = 0;

                        GrandTotal += Total;
                        TempExcelBuffer.AddColumn(Format(Total), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                    until Date.Next() = 0;

                //Add Total Of G/L Account
                TempExcelBuffer.AddColumn(Format(GrandTotal), false, '', True, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.NewRow();
            until GLAcc.Next() = 0;
    end;

    local procedure CloseExcel()
    begin
        TempExcelBuffer.CloseBook();
        TempExcelBuffer.SetFriendlyFilename('Monthly Trial Balance Report');
        TempExcelBuffer.OpenExcel();
    end;
}