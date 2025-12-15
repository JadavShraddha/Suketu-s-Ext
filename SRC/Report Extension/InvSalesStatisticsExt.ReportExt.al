reportextension 50101 "Inv - Sales Statistics Ext" extends "Inventory - Sales Statistics"
{
    dataset
    {
        add(Item)
        {
            column(Net_Sales; Net_Sales) { }
            column(VatAmount; VatAmount) { }
            column(VAT; VAT) { }
            column(COGSAmount; COGSAmount2) { }
            column(InvoiceAmount; InvoiceAmount) { }
            column(ReferenceNo; "Item Category Code") { }
            column(Group; Group) { }
            column(Item_Reference_Number; "Item Reference Number") { }
        }

        modify(Item)
        {
            trigger OnAfterAfterGetRecord()
            var
                ItemCat: Record "Item Category";
            begin
                CalculateCustomFields();

                Clear(Group);
                if ItemCat.Get(Item."Item Category Code") then
                    Group := ItemCat."Parent Category";
            end;

            trigger OnBeforePreDataItem()
            begin
                if FilterWithChild <> '' then
                    Item.SetFilter("Item Category Code", FilterWithChild);
            end;
        }
    }

    rendering
    {
        layout("Inventory Sales Statistics Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\InventorySalesStatisticsCustom.rdl';
        }
    }
    trigger OnPreReport()
    var
       ReportHandler: Codeunit "Report Handler";
    begin
        //change the item category filter to include child categories
        ItemFilter2 := Item.GetFilter("Item Category Code");
        if ItemFilter2 <> '' then 
                    FilterWithChild := ReportHandler.CreateItemCategoryFilter(ItemFilter2).Substring(2);
    end;

    var
        VAT: Decimal;
        VatAmount: Decimal;
        VatAmount2: Decimal;
        Net_Sales: Decimal;
        COGSAmount2: Decimal;
        InvoiceAmount: Decimal;
        ReferenceNo: Text[20];
        Group: Text[20];
        FilterWithChild: Text;
        ItemFilter2: Text;

    local procedure CalculateCustomFields()
    var
        ItemStatisticsBuffer: Record "Item Statistics Buffer";
        GeneralLedgerSetup: Record "General Ledger Setup";
        ValueEntry: Record "Value Entry";
        SalesInvline: Record "Sales Invoice Line";
        SalesCreditMemoLine: Record "Sales Cr.Memo Line";
    begin
        Clear(Net_Sales);
        Clear(VatAmount2);
        Clear(InvoiceAmount);
        Clear(ValueEntry);
        Clear(SalesInvline);
        Clear(VatAmount);

        // Get General Ledger Setup (for rounding precision)
        GeneralLedgerSetup.Get();

        // Initialize buffer with same filters used in base report
        ItemStatisticsBuffer.SetRange("Item Filter", Item."No.");
        ItemStatisticsBuffer.SetRange("Item Ledger Entry Type Filter", ItemStatisticsBuffer."Item Ledger Entry Type Filter"::Sale);
        ItemStatisticsBuffer.SetFilter("Entry Type Filter", '<>%1', ItemStatisticsBuffer."Entry Type Filter"::Revaluation);

        // Apply same date/location/dimension filters if needed
        if Item.GetFilter("Date Filter") <> '' then begin
            ValueEntry.SetFilter("Posting Date", Item.GetFilter("Date Filter"));
            ItemStatisticsBuffer.SetFilter("Date Filter", Item.GetFilter("Date Filter"));
        end;
        if Item.GetFilter("Location Filter") <> '' then begin
            ItemStatisticsBuffer.SetFilter("Location Filter", Item.GetFilter("Location Filter"));
            ValueEntry.SetFilter("Location Code", Item.GetFilter("Location Filter"));
        end;
        if Item.GetFilter("Variant Filter") <> '' then
            ItemStatisticsBuffer.SetFilter("Variant Filter", Item.GetFilter("Variant Filter"));
        if Item.GetFilter("Global Dimension 1 Filter") <> '' then
            ItemStatisticsBuffer.SetFilter("Global Dimension 1 Filter", Item.GetFilter("Global Dimension 1 Filter"));
        if Item.GetFilter("Global Dimension 2 Filter") <> '' then
            ItemStatisticsBuffer.SetFilter("Global Dimension 2 Filter", Item.GetFilter("Global Dimension 2 Filter"));

        // Calculate fields
        ItemStatisticsBuffer.CalcFields("Cost Amount (Actual)", "Cost Amount (Non-Invtbl.)", "Invoiced Quantity", "Sales Amount (Actual)");
        // Calculate COGS as per base logic
        COGSAmount2 := ItemStatisticsBuffer."Cost Amount (Actual)" + ItemStatisticsBuffer."Cost Amount (Non-Invtbl.)";
        Net_Sales := ItemStatisticsBuffer."Sales Amount (Actual)";

        ValueEntry.SetFilter("Item Ledger Entry Type", Format(ValueEntry."Item Ledger Entry Type"::Sale));
        ValueEntry.SetFilter("Item No.", Item."No.");
        if ValueEntry.FindSet() then
            repeat
                if ValueEntry."Document Type" = ValueEntry."Document Type"::"Sales Invoice" then begin
                    SalesInvline.SetRange(Type, SalesInvline.Type::Item);
                    SalesInvline.SetRange("Document No.", ValueEntry."Document No.");
                    SalesInvline.SetRange("Line No.", ValueEntry."Document Line No.");
                    if SalesInvline.FindFirst() then
                        VatAmount += SalesInvline."Amount Including VAT" - SalesInvline."VAT Base Amount";
                end
                else
                    if ValueEntry."Document Type" = ValueEntry."Document Type"::"Sales Credit Memo" then begin
                        SalesCreditMemoLine.SetRange(Type, SalesInvline.Type::Item);
                        SalesCreditMemoLine.SetRange("Document No.", ValueEntry."Document No.");
                        SalesCreditMemoLine.SetRange("Line No.", ValueEntry."Document Line No.");
                        if SalesCreditMemoLine.FindFirst() then
                            VatAmount -= SalesInvline."Amount Including VAT" - SalesInvline."VAT Base Amount";
                    end;
            until ValueEntry.Next() = 0;
        InvoiceAmount := Net_Sales + VatAmount;
    end;
}