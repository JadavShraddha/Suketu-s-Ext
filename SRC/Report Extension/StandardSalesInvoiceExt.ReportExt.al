reportextension 50112 "Standard Sales invoice Ext" extends "Standard Sales - Invoice"
{
    dataset
    {
        add(Header)
        {
            column(QR_String;QRCodeText){}
            column(PGN_Invoice_Type;"PGN Invoice Type"){}
        }
        modify(Header)
        {
            trigger OnAfterAfterGetRecord()
            var
                BarcodeFontProvider2D: Interface "Barcode Font Provider 2D";
                BarcodeSymbology2D: Enum "Barcode Symbology 2D";
                QRText: Text;
            begin
                QRText := "QR String";
                BarcodeFontProvider2D := Enum::"Barcode Font Provider 2D"::IDAutomation2D;
                BarcodeSymbology2D := Enum::"Barcode Symbology 2D"::"QR-Code";
                QRCodeText := BarcodeFontProvider2D.EncodeFont(QRText, BarcodeSymbology2D);
            end;
        }
    }

    rendering
    {
        layout("Sales Invoice Custom Layout")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\StandardSalesInvoice.rdl';
        }
    }

    var
    QRCodeText: Text;
}