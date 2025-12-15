reportextension 50108 "Vend Detail Trial Bal Custom" extends "Vendor - Detail Trial Balance"
{
    dataset
    {
        add("Vendor Ledger Entry")
        {
            column(Invoice_Reference_No_; "External Document No.") { }
            column(rowNo; rowNo) { }
        }

        modify("Vendor Ledger Entry")
        {
            trigger OnAfterPreDataItem()
            begin
                // "Vendor Ledger Entry".SetFilter("Document Type", Format("Vendor Ledger Entry"."Document Type"::Invoice));
                rowNo += 1;
            end;
        }

        addfirst("Vendor Ledger Entry")
        {
            dataitem("Purch. Inv. Line"; "Purch. Inv. Line")
            {
                DataItemLink = "Document No." = field("Document No.");
                column(Document_No_; "Document No.") { }
                column(PO_LI; "Order Line No." / 10000) { }
                column(Order_No_; "Order No.") { }
                column(Item_Code_; "No.") { }
                column(Item_Reference_No_; "Item Reference No.") { }
                column(Item_Name; Description) { }
                column(IR_Qty; Quantity) { }
                column(Rate_USD; "Line Amount") { }
                // column(rowNo; rowNo) { }

                trigger OnPreDataItem()
                begin
                    "Purch. Inv. Line".SetRange(Type, Type::Item);
                end;

                trigger OnAfterGetRecord()
                begin
                    // rowNo += 1;
                end;
            }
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
        layout("Vendor Detail Trial Balance Custom")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\VendorDetailTrialBalanceCustom.rdl';
        }
    }

    trigger OnPreReport()
    begin
        rowNo := 0;
    end;

    var
        rowNo: Integer;
}