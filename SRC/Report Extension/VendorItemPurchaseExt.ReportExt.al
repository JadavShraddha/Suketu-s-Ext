reportextension 50102 "Vendor Item Purchase Ext" extends "Vendor/Item Purchases"
{
    dataset
    {
        // Add changes to dataitems and columns here
    }

    requestpage
    {
        // Add changes to the requestpage here  
    }

    rendering
    {
        layout("Vendor Item Purchase Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\VendorItemPurchaseCustom.rdl';
        }
    }
}