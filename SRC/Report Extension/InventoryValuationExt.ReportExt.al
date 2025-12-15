reportextension 50104 "Inventory Valuation Ext" extends "Inventory Valuation"
{
    dataset
    {
        add(Item)
        {
            column(Item_Category_Code; "Item Category Code") { }
            column(Part_No_; "Part No.") { }
            column(Date_Filter; "Date Filter") { }
            column(SDate; StartDate) { }
            column(EDate; EndDate) { }
        }

        modify(Item)
        {
            trigger OnBeforePreDataItem()
            begin
                if LocationFilter <> '' then
                    Item.SetFilter("Location Filter", LocationFilter);

                if FilterWithChild <> '' then
                    Item.SetFilter("Item Category Code", FilterWithChild);
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(EndingDate)
            {
                field(LocationFilter; LocationFilter)
                {
                    Caption = 'Location Filter';
                    ToolTip = 'Location Filter';
                    ApplicationArea = All;
                    TableRelation = Location.Code;
                }
            }
        }
    }
    rendering
    {
        layout("Inventory Valuation Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\InventoryValuationCustom.rdl';
        }
    }

    trigger OnPreReport()
    var
        ReportHandler: Codeunit "Report Handler";
        CatFilter: Text;
        ItemFilterList: List of [Text];
    begin
        //change the item category filter to include child categories
        if ItemFilter <> '' then begin
            ItemFilterList := ItemFilter.Split(',');
            foreach CatFilter in ItemFilterList do
                if CatFilter.Contains('Item Category Code:') then begin
                    FilterWithChild := ReportHandler.CreateItemCategoryFilter(CatFilter.Substring(21)).Substring(2);
                    ItemFilter := ItemFilter.Replace(CatFilter, 'Item Category Code: ' + FilterWithChild);
                end;
        end;
    end;

    var
        LocationFilter: Text;
        FilterWithChild: Text;
}