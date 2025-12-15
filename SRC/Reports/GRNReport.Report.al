report 50122 "GRN Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = "GRN Report Layout";

    dataset
    {
        dataitem("Purch. Rcpt. Line"; "Purch. Rcpt. Line")
        {
            RequestFilterFields = "Buy-from Vendor No.";
            column(GRN_Line_No_; "Line No.") { }
            column(GRN; "Document No.") { }
            column(GRN_Date; "Posting Date") { }
            column(GRN_Quantity; Quantity) { }
            column(PO; "Order No.") { }
            column(PO_LI; "Order Line No." / 10000) { }
            column(Account_Code; "Buy-from Vendor No.") { }
            column(Account_Name; Vendor_Name) { }
            column(Item_Code_; "No.") { }
            column(Rate_USD; UnitCost) { }
            column(Total; UnitCost * Quantity) { }
            column(Item_Name; Description) { }
            column(Created_User_; UserId) { }
            column(ReportTxt; ReportTxt) { }
            column(Company_Name_; COMPANYPROPERTY.DisplayName()) { }
            column(sDate; sDate) { }
            column(eDate; eDate) { }
            column(ItemFilter; ItemFilter) { }
            column(GroupFilter; GroupFilter) { }
            column(VendorFilter; VendorFilter) { }
            column(RowNo; RowNo) { }
            column(BAYAN_No; BAYAN_No) { }
            column(BAYAN_Date; BAYAN_Date) { }
            column(Item_Ref_No; Item_Ref_No) { }
            column(Location_Code; "Location Code") { }
            column(Location_Name; Location_Name) { }

            dataitem("Item Ledger Entry"; "Item Ledger Entry")
            {
                column(ILE_Entry_No_; "Entry No.") { }
                column(Serial_No_; "Serial No.") { }
                column(External_Document_No_; "External Document No.") { }

                trigger OnPreDataItem()
                begin
                    "Item Ledger Entry".SetFilter("Document Type", '%1', "Item Ledger Entry"."Document Type"::"Purchase Receipt");
                    "Item Ledger Entry".SetFilter("Document No.", '%1', "Purch. Rcpt. Line"."Document No.");
                    "Item Ledger Entry".SetFilter("Item No.", '%1', "Purch. Rcpt. Line"."No.");
                    "Item Ledger Entry".SetFilter("Document Line No.", '%1', "Purch. Rcpt. Line"."Line No.");
                end;
            }
            dataitem("Purch. Inv. Header"; "Purch. Inv. Header")
            {
                // DataItemLink = "Order No." = field("Order No.");

                column(Inv_No_; "No.") { }

                trigger OnPreDataItem()
                var
                    PurchRcptHdr: Record "Purch. Rcpt. Header";
                begin
                    if PurchRcptHdr.Get("Purch. Rcpt. Line"."Document No.") then
                        "Purch. Inv. Header".SetFilter("Posting Description", PurchRcptHdr."Posting Description")
                    else
                        "Purch. Inv. Header".SetRange("Order No.", "Purch. Rcpt. Line"."Order No.");

                    if (sDate <> 0D) and (EDate <> 0D) then
                        "Purch. Inv. Header".SetRange("Posting Date", sDate, EDate)
                    else
                        if sDate <> 0D then
                            "Purch. Inv. Header".SetFilter("Posting Date", Format(sDate) + '..')
                        else
                            if sDate <> 0D then
                                "Purch. Inv. Header".SetFilter("Posting Date", '..' + Format(EDate));
                end;
            }
            trigger OnAfterGetRecord()
            var
                Vendor: Record Vendor;
                PurchRcptHeader: Record "Purch. Rcpt. Header";
                Item: Record Item;
                Location: Record Location;
            begin
                RowNo += 1;

                if Vendor.Get("Buy-from Vendor No.") then
                    Vendor_Name := Vendor.Name
                else
                    Vendor_Name := '';

                Clear(Location);
                if Location.Get("Location Code") then
                    Location_Name := Location.Name;

                Clear(Item_Ref_No);
                if Item.Get("Purch. Rcpt. Line"."No.") then begin
                    Item_Ref_No := Item."Item Reference Number";
                    UnitCost := Item."Unit Cost";
                end;

                Clear(BAYAN_No);
                if PurchRcptHeader.Get("Purch. Rcpt. Line"."Document No.") then begin
                    BAYAN_No := PurchRcptHeader."BAYAN No.";
                    BAYAN_Date := PurchRcptHeader."BAYAN Date";
                end;
            end;

            trigger OnPreDataItem()
            begin
                "Purch. Rcpt. Line".SetRange(Type, Type::Item);

                if (sDate <> 0D) and (EDate <> 0D) then
                    "Purch. Rcpt. Line".SetRange("Posting Date", sDate, EDate)
                else
                    if sDate <> 0D then
                        "Purch. Rcpt. Line".SetFilter("Posting Date", Format(sDate) + '..')
                    else
                        if sDate <> 0D then
                            "Purch. Rcpt. Line".SetFilter("Posting Date", '..' + Format(EDate));

                if ItemFilter <> '' then
                    "Purch. Rcpt. Line".SetFilter("No.", ItemFilter);

                if GroupFilter <> '' then
                    "Purch. Rcpt. Line".SetFilter("Item Category Code", GroupFilter);

                if VendorFilter <> '' then
                    "Purch. Rcpt. Line".SetFilter("Buy-from Vendor No.", VendorFilter);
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
                group(Filters)
                {
                    field(StartDate; sDate)
                    {
                        Caption = 'Start Date';
                        ToolTip = 'Start Date';
                        ApplicationArea = All;
                    }

                    field(EndDate; eDate)
                    {
                        Caption = 'End Date';
                        ToolTip = 'End Date';
                        ApplicationArea = All;
                    }
                    field(ItemFilter; ItemFilter)
                    {
                        Caption = 'Item Filter';
                        ToolTip = 'Item Filter';
                        ApplicationArea = All;
                        TableRelation = Item."No.";
                    }
                    field(GroupFilter; GroupFilter)
                    {
                        Caption = 'Item Group Filter';
                        ToolTip = 'Item Group Filter';
                        ApplicationArea = All;
                        TableRelation = "Item Category".Code;
                    }
                    field(VendorFilter; VendorFilter)
                    {
                        Caption = 'Vendor Filter';
                        ToolTip = 'Vendor Filter';
                        ApplicationArea = All;
                        TableRelation = Vendor."No.";
                    }
                }
            }
        }
    }

    rendering
    {
        layout("GRN Report Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\GRN Report.rdl';
        }
    }

trigger OnPreReport()
    var
       ReportHandler: Codeunit "Report Handler";
    begin
        //change the item category filter to include child categories
        if GroupFilter <> '' then 
                    GroupFilter := ReportHandler.CreateItemCategoryFilter(GroupFilter).Substring(2);
    end;
    var
        ReportTxt: Label 'GRN Report';
        sDate, eDate : date;
        RowNo: Integer;
        Vendor_Name: Text;
        Location_Name: Text;
        BAYAN_No: Text;
        BAYAN_Date: Date;
        Item_Ref_No: Text;
        ItemFilter: Text;
        VendorFilter: Text;
        GroupFilter: Text;
        UnitCost: Decimal;
        FilterWithChild: Text;
}