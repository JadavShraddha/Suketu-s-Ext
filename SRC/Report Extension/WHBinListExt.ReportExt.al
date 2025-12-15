reportextension 50106 "WH Bin List Ext" extends "Warehouse Bin List"
{
    dataset
    {
        // Add changes to dataitems and columns here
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
        layout("Bin Master")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\WarehouseBinListCustom.rdl';
        }
    }
}