reportextension 50111 "Customer List Ext" extends "Customer - List"
{
    dataset
    {
        add(Customer)
        {
            column(Primary_Contact_No_; "Primary Contact No.") { }
            column(E_Mail; "E-Mail") { }
            column(VAT_Registration_No_; "VAT Registration No.") { }
            column(SalespersonName; SalespersonName) { }
            column(Name; Name) { }
            column(Gen__Bus__Posting_Group; "Gen. Bus. Posting Group") { }
            column(CR; CR) { }
            column(Address; Address) { }
            column(Address_2;"Address 2"){}
            column(Country_Region_Code;CountryName){}
            column(City; City) { }
        }

        modify(Customer)
        {
            trigger OnAfterAfterGetRecord()
            var
                SalesPerson: Record "Salesperson/Purchaser";
                CountryRegion: Record "Country/Region";
            begin
                if SalesPerson.Get("Salesperson Code") then
                    SalespersonName := SalesPerson.Name
                else
                    SalespersonName := '';

                Clear(CountryName);
                if countryRegion.Get("Country/Region Code") then
                    CountryName := CountryRegion.Name;
            end;
        }
    }

    requestpage
    {
        // Add changes to the requestpage here
    }

    rendering
    {
        layout(CustomerListCustom)
        {
            Type = RDLC;
            LayoutFile = 'SRC\Report Layout\CustomerListCustom.rdl';
        }
    }

    var
        SalespersonName: Text;
        CountryName: Text;
}