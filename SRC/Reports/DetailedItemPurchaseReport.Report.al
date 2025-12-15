report 50108 "Detailed Item Purchase Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "Detailed Item Purchase Report(RDLC)";

    dataset
    {
        dataitem("Purch. Inv. Header"; "Purch. Inv. Header")
        {
            column(Invoice_No_; "No.") { }
            column(Posting_Date; "Posting Date") { }
            column(Month; Date2DMY("Posting Date", 2)) { }
            column(Buy_from_Vendor_No_; "Buy-from Vendor No.") { }
            column(Vendor_Name; "Buy-from Vendor Name") { }
            column(PO_No_; "Order No.") { }
            column(YourInv; "Vendor Invoice No.") { }
            column(YourRef; "Your Reference") { }
            column(ReportTxt; ReportTxt) { }
            column(Created_User_; UserId) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(RowNo; RowNo) { }
            column(SDate; SDate) { }
            column(EDate; EDate) { }
            column(DateFilter;DateFilter){}
            column(itemFilter; itemFilter) { }
            column(ItemGroupFilter; ItemGroupFilter) { }
            column(BAYAN_No_; "BAYAN No.") { }
            dataitem("Purch. Inv. Line"; "Purch. Inv. Line")
            {
                DataItemLink = "Document No." = field("No.");

                column(Item_No_; "No.") { }
                column(Line_No_; "Line No.") { }
                column(Item_Group; "Item Category Code") { }
                column(Description; Description) { }
                column(UoM; "Unit of Measure") { }
                column(Quantity; Quantity) { }
                column(VAT__; "Amount Including VAT" - Amount) { }
                column(Amount; "Line Amount") { }
                column(Purchase_Amount; "Amount Including VAT") { }
                column(Item_Ref_Number; Item_Ref_Number) { }

                dataitem("Purch. Rcpt. Header"; "Purch. Rcpt. Line")
                {
                    DataItemLink = "Order No." = field("Order No."),
                                    "No." = field("No.") ;
                    DataItemTableView = sorting("Document No.", "Line No.");

                    column(GRN_No; "Document No.") { }
                    column(Order_No_; "Order No.") { }
                    column(Purch_Rcpt_No_; "No.") { }

                    dataitem("Item Ledger Entry";"Item Ledger Entry")
                    {
                        DataItemLink = "Document No." = field("Document No."),
                                        "Item No." = field("No.");
                        DataItemTableView = sorting("Entry No.");

                        column(Serial_No_;"Serial No.") { }

                        trigger OnPreDataItem()
                        begin
                            "Item Ledger Entry".SetRange("Document Type", "Item Ledger Entry"."Document Type"::"Purchase Receipt");
                            "Item Ledger Entry".SetRange("Entry Type", "Item Ledger Entry"."Entry Type"::Purchase);
                        end;
                    }

                    trigger OnPreDataItem()
                    begin
                        // if "Purch. Inv. Line"."Order No." <> '' then
                        //     "Purch. Rcpt. Header".SetRange("Order No.", "Purch. Inv. Line"."Order No.");
                        // else
                        //     if "Purch. Inv. Header"."Posting Description" <> '' then
                        //         "Purch. Rcpt. Header".SetRange("Posting Description", "Purch. Inv. Header"."Posting Description");

                        if (SDate <> 0D) and (EDate <> 0D) then
                            "Purch. Rcpt. Header".SetRange("Posting Date", SDate, EDate)
                        else
                            if SDate <> 0D then
                                "Purch. Rcpt. Header".SetFilter("Posting Date", Format(SDate) + '..')
                            else
                                if EDate <> 0D then
                                    "Purch. Rcpt. Header".SetFilter("Posting Date", '..' + Format(EDate));

                        "Purch. Rcpt. Header".SetRange(Type, "Purch. Rcpt. Header".Type::Item);
                        "Purch. Rcpt. Header".SetFilter(Quantity, '<>0');
                    end;
                }


                trigger OnAfterGetRecord()
                var
                    Item: Record Item;
                begin
                    Clear(Item_Ref_Number);
                    if Item.Get("Purch. Inv. Line"."No.") then
                        Item_Ref_Number := Item."Item Reference Number";
                end;

                trigger OnPreDataItem()
                begin
                    "Purch. Inv. Line".SetRange(Type, "Purch. Inv. Line".Type::Item);

                    if itemFilter <> '' then
                        "purch. Inv. Line".SetFilter("No.", itemFilter);

                    if ItemGroupFilter <> '' then
                        "Purch. Inv. Line".SetFilter("Item Category Code", ItemGroupFilter);
                end;
            }
            trigger OnAfterGetRecord()
            var
                PIL: Record "Purch. Inv. Line";
            begin
                RowNo += 1;

                // To check whether any item lines exist for the selected filters
                PIL.SetRange(Type, PIL.Type::Item);
                if itemFilter <> '' then
                    PIL.SetFilter("No.", itemFilter);

                if ItemGroupFilter <> '' then
                    PIL.SetFilter("Item Category Code", ItemGroupFilter);

                if DateFilter <> '..' then
                    PIL.SetFilter("Posting Date", DateFilter);
                PIL.SetFilter("Document No.", "Purch. Inv. Header"."No.");
                PIL.SetRange(Type, PIL.Type::Item);
                if PIL.Count = 0 then
                    CurrReport.Skip();
            end;

            trigger OnPreDataItem()
            var
                PIL: Record "Purch. Inv. Line";
            begin
                if (SDate <> 0D) and (EDate <> 0D) then
                    "Purch. Inv. Header".SetRange("Posting Date", SDate, EDate)
                else
                    if SDate <> 0D then
                        "Purch. Inv. Header".SetFilter("Posting Date", Format(SDate) + '..')
                    else
                        if EDate <> 0D then
                            "Purch. Inv. Header".SetFilter("Posting Date", '..' + Format(EDate));


                // To check whether any item lines exist for the selected filters
                DateFilter := Format(SDate) + '..' + Format(EDate);

                PIL.SetRange(Type, PIL.Type::Item);
                if itemFilter <> '' then
                    PIL.SetFilter("No.", itemFilter);

                if ItemGroupFilter <> '' then
                   PIL.SetFilter("Item Category Code", ItemGroupFilter);

                if DateFilter <> '..' then
                    PIL.SetFilter("Posting Date", DateFilter);

                PIL.SetRange(Type, PIL.Type::Item);
                if PIL.Count = 0 then 
                    CurrReport.Skip();

                RowNo := 0;

            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group("Date Filter")
                {
                    field(StartDate; SDate)
                    {
                        Caption = 'Start Date';
                        Visible = true;
                        ToolTip = 'Specifies the date from which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                    field(EndDate; EDate)
                    {
                        Caption = 'End Date';
                        Visible = true;
                        ToolTip = 'Specifies the End date till  which the report or batch job processes information.';
                        ApplicationArea = All;
                    }
                    field(ItemFilter; itemFilter)
                    {
                        Caption = 'Item';
                        ToolTip = 'Item';
                        ApplicationArea = all;
                        Visible = true;
                        TableRelation = Item;
                    }
                    field(ItemGroupFilter; ItemGroupFilter)
                    {
                        Caption = 'Item Category Code';
                        ToolTip = 'Item Category Code';
                        ApplicationArea = all;
                        TableRelation = "Item Category";
                    }
                }
            }
        }
    }

    rendering
    {
        layout("Detailed Item Purchase Report(RDLC)")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\Detailed Item Purchase Report(RDLC).rdl';
        }
    }

    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
    begin
        //change the item category filter to include child categories
        ItemFilter2 := ItemGroupFilter;
        if ItemFilter2 <> '' then
            ItemGroupFilter := ReportHandler.CreateItemCategoryFilter(ItemFilter2).Substring(2);
    end;

    var
        SDate: Date;
        EDate: Date;
        Month, RowNo : Integer;
        ReportTxt: Label 'Detailed Item Purchase';
        DateFilter: Text;
        Item_Ref_Number: Code[20];
        itemFilter: Code[200];
        ItemGroupFilter: Code[20];
        FilterWithChild: Text;
        ItemFilter2: Text;
}