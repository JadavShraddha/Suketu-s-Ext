pageextension 50301 "Chart Of Account Ext 2" extends "Chart of Accounts"
{
    actions
    {
        addafter("Trial Balance by Period")
        {
            action("Trial Balance Summary By Period")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Trial Balance Summary By Period';
                Image = "Report";
                Promoted = true;
                PromotedCategory = Report;
                RunObject = Report "Trial Balance";
                ToolTip = 'View trial balance summary by period';
            }
            action("Trial Balance By Month")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Trial Balance By Month';
                Image = "Report";
                Promoted = true;
                PromotedCategory = Report;
                RunObject = report "Trial Balance By Month";

            }
        }
    }
}