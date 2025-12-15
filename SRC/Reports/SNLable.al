
report 50105 "SN Label Customized"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'SN Label';
    // WordMergeDataItem = "Serial No. Information";
    DefaultRenderingLayout = Word;

    dataset
    {
        dataitem("Reservation Entry"; "Reservation Entry")
        {
            RequestFilterFields = "Source ID";
            column(Entry_No_; "Entry No.") { }
            column(Source_ID; "Source ID") { }
            dataitem("Serial No. Information"; "Serial No. Information")
            {
                // DataItemTableView = sorting("Item No.");
                // RequestFilterFields = "Item No.";
                // RequestFilterHeading = 'Serial No. Information';

                DataItemLink = "Serial No." = field("Serial No.");

                column(ItemNo; "Item No.")
                {
                }

                column(Description; "Description")
                {
                }

                column(Variant_Code; "Variant Code")
                {
                }

                column(SerialNo; SerialNoCode)
                {
                }

                column(SerialNo_2D; SerialNoQRCode)
                {
                }

                trigger OnAfterGetRecord()
                var
                    Item: Record "Item";
                    BarcodeString: Text;
                    BarcodeFontProvider: Interface "Barcode Font Provider";
                    BarcodeFontProvider2D: Interface "Barcode Font Provider 2D";

                begin
                    // Declare the barcode provider using the barcode provider interface and enum
                    BarcodeFontProvider := Enum::"Barcode Font Provider"::IDAutomation1D;
                    BarcodeFontProvider2D := Enum::"Barcode Font Provider 2D"::IDAutomation2D;

                    Item.SetLoadFields(Item.Description);
                    Item.Get("Item No.");
                    Description := Item.Description;

                    // Set data string source 
                    if "Serial No." <> '' then begin
                        // Description := Item.Description;
                        BarcodeString := "Serial No.";
                        // Validate the input
                        BarcodeFontProvider.ValidateInput(BarcodeString, BarcodeSymbology);
                        // Encode the data string to the barcode font
                        SerialNoCode := BarcodeFontProvider.EncodeFont(BarcodeString, BarcodeSymbology);
                        SerialNoQRCode := BarcodeFontProvider2D.EncodeFont(BarcodeString, BarcodeSymbology2D);
                    end
                end;

            }
        }
    }
    requestpage
    {

    }
    rendering
    {
        layout(Word)
        {
            Type = Word;
            LayoutFile = 'SRC\Report Layout\SNLabelCustomized.docx';
        }
        layout("SN Label Customized(RDLC)")
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\SN Label Customized(RDLC).rdl';
        }
        layout(defaulLayout)
        {
            Type = Word;
            LayoutFile = 'SRC\Report Layout\word.docx';
        }
    }

    var
        BarcodeSymbology: Enum "Barcode Symbology";
        BarcodeSymbology2D: Enum "Barcode Symbology 2D";
        SerialNoCode: Text;
        SerialNoQRCode: Text;
        SNLable: Report "SN Label";


    trigger OnInitReport()
    begin
        BarcodeSymbology := Enum::"Barcode Symbology"::Code39;
        BarcodeSymbology2D := Enum::"Barcode Symbology 2D"::"QR-Code";
    end;
}
