reportextension 50100 "Trial Balance Ext" extends "Trial Balance"
{
    dataset
    {
        add("G/L Account")
        {
            column(Account_Type; "Income/Balance") { }
        }

        add(Integer)
        {
            column(beginningBalance; beginningBalance) { }
            column(creditAmount; creditAmount) { }
            column(debitAmount; debitAmount) { }
            column(netChange; netChange) { }
            column(endingBalance; endingBalance) { }
        }

        modify(Integer)
        {
            trigger OnAfterAfterGetRecord()
            var
                GLAcc: Record "G/L Account";
                GLEntry: Record "G/L Entry";
                StartDate: Date;
                EndDate: Date;
                FilterText: Text;
                FromText: Text;
            begin
                //get the starting date from date filter for beginning balance calculation
                FilterText := "G/L Account".GetFilter("Date Filter");

                // Parse StartDate and EndDate from the filter (supports ".." range)
                if FilterText <> '' then
                    if StrPos(FilterText, '..') > 0 then begin
                        FromText := CopyStr(FilterText, 1, StrPos(FilterText, '..') - 1);
                        if FromText <> '' then
                            Evaluate(StartDate, FromText);
                        FromText := CopyStr(FilterText, StrPos(FilterText, '..') + 2);
                        if FromText <> '' then
                            Evaluate(EndDate, FromText);
                    end else
                        Evaluate(StartDate, FilterText);

                // Clear previous values
                Clear(beginningBalance);
                Clear(creditAmount);
                Clear(debitAmount);
                Clear(GLEntry);
                Clear(GLAcc);

                // Calculate Beginning Balance
                GLAcc.SetFilter("No.", "G/L Account"."No.");
                if FilterText <> '' then
                    GLAcc.SetRange("Date Filter", 0D, StartDate - 1);
                if GLAcc.FindLast() then begin
                    GLAcc.CalcFields("Balance at Date");
                    beginningBalance := GLAcc."Balance at Date";
                end;

                //Apply appropriate filter for entries to calculate Debit and Credit Amounts
                if ("G/L Account"."Account Type" = "G/L Account"."Account Type"::Total) or ("G/L Account"."Account Type" = "G/L Account"."Account Type"::"End-Total") then
                    GLEntry.SetFilter("G/L Account No.", "G/L Account".Totaling)
                else
                    GLEntry.SetFilter("G/L Account No.", "G/L Account"."No.");

                GLEntry.SetRange("Posting Date", StartDate, EndDate);
                if GLEntry.FindSet() then
                    repeat
                        if GLEntry.Amount < 0 then
                            creditAmount += GLEntry.Amount
                        else
                            debitAmount += GLEntry.Amount;
                    until GLEntry.Next() = 0;

                netChange := creditAmount + debitAmount;
                endingBalance := beginningBalance + netChange;
            end;
        }
    }

    rendering
    {
        layout("Trial Balance Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Trial Balance Custom.rdl';
        }
    }

    var
        beginningBalance: Decimal;
        creditAmount: Decimal;
        debitAmount: Decimal;
        netChange: Decimal;
        endingBalance: Decimal;
}