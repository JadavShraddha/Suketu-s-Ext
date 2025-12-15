reportextension 50105 "Item Price List Ext" extends "Item Price List"
{
    dataset
    {
        add(Item)
        {
            column(Item_Reference_Number; "Item Reference Number") { }
            column(Item_Category_Code; "Item Category Code") { }
            column(Group; Group) { }
        }

        modify(Item)
        {
            trigger OnAfterAfterGetRecord()
            var
                ItemCat: Record "Item Category";
            begin
                Clear(Group);
                if ItemCat.Get("Item Category Code") then
                    Group := ItemCat."Parent Category";
            end;

            trigger OnBeforePreDataItem()
            begin
                if FilterWithChild <> '' then
                    Item.SetFilter("Item Category Code", FilterWithChild);
            end;
        }
    }

    requestpage
    {
        layout
        {
            modify(Options)
            {
                Visible = false;
            }
        }
    }

    rendering
    {
        layout("Item Master")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\ItemPriceListCustom.rdl';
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
        Group: Code[20];
        FilterWithChild: Text;
        ItemFilter2: Text;
}