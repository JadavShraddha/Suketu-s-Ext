pageextension 50300 "Account Role Center Ext 2" extends "Accountant Role Center"
{
    actions
    {
        addafter("Posted Documents")
        {
            group("Tamimi Reports")
            {
                Caption = 'Tamimi Reports';
                // ApplicationArea = All;
                Visible = true;
                action("Trial Balance")
                {
                    Caption = 'Trial Balance';
                    RunObject = report "Trial Balance";
                    ApplicationArea = All;
                }
                action("Trial Balance By Month")
                {
                    Caption = 'Trial Balance By Month';
                    RunObject = report "Trial Balance By month";
                    ApplicationArea = All;
                }
                action("Receivable Aging")
                {
                    Caption = 'Receivable Aging';
                    RunObject = report "Aged Accounts Receivable";
                    ApplicationArea = All;
                }
                action("Sales By Invoice")
                {
                    Caption = 'Sales By Invoice';
                    RunObject = report SalesByInvoiceNo;
                    ApplicationArea = All;
                }
                action("Detailed Item Sales")
                {
                    Caption = 'Detailed Item Sales';
                    RunObject = report "Detailed Item Sales";
                    ApplicationArea = All;
                }
                action("Stock on Sales Order")
                {
                    Caption = 'Stock on Sales Order';
                    RunObject = report "Stock On Sales Order";
                    ApplicationArea = All;
                }
                action("Item Sold Summary")
                {
                    Caption = 'Item Sold Summary';
                    RunObject = report "Inventory - Sales Statistics";
                }
                action("Customer Master")
                {
                    Caption = 'Customer Master';
                    RunObject = report "Customer - List";
                    ApplicationArea = All;
                }
                action("SO Link Analysis")
                {
                    Caption = 'SO Link Analysis';
                    RunObject = report "SO Link Analysis";
                    ApplicationArea = All;
                }
                action("Salesperformance Report")
                {
                    Caption = 'Sales Performance Report';
                    RunObject = report "Salesperson - Sales statistics";
                    ApplicationArea = All;
                }
                action("Customer Outstanding Summary")
                {
                    Caption = 'Customer Outstanding Summary';
                    RunObject = report "Customer - Trial Balance";
                    ApplicationArea = All;
                }
                // action("Inventory Valuation")
                // {
                //     Caption = 'Inventory Valuation';
                //     RunObject = report "Inventory Valuation";
                //     ApplicationArea = All;
                // }
                // action("Aged Account Payable")
                // {
                //     Caption = 'Aged Account Payable';
                //     RunObject = report "Aged Accounts Payable";
                //     ApplicationArea = All;
                // }
                // action("Aged Account Receivable")
                // {
                //     Caption = 'Aged Account Receivable';
                //     RunObject = report "Aged Accounts Receivable";
                //     ApplicationArea = All;
                // }
                // action("Customer Trial Balance")
                // {
                //     Caption = 'Customer Trial Balance';
                //     RunObject = report "Customer - Detail Trial Bal.";
                //     ApplicationArea = All;
                // }
                // action("Stock Transfer Report")
                // {
                //     Caption = 'Stock Transfer Report';
                //     RunObject = report "Inventory Movement";
                //     ApplicationArea = All;
                // }
                // action("Stock Report")
                // {
                //     Caption = 'Stock Report';
                //     RunObject = report "Inventory - List";
                //     ApplicationArea = All;
                // }
                // action("STOCK-ON ORDER - SALES")
                // {
                //     Caption = 'STOCK-ON ORDER - SALES';
                //     RunObject = report "Inventory Order Details";
                //     ApplicationArea = All;
                // }
                // action("Stock Transfer")
                // {
                //     Caption = 'Stock Transfer';
                //     RunObject = report "Inventory - Inbound Transfer";
                //     ApplicationArea = All;
                // }

                // action("Item Price List")
                // {
                //     Caption = 'Item Price List';
                //     RunObject = report "Item Price List";
                //     ApplicationArea = All;
                // }
                // action("Stock Analysis")
                // {
                //     Caption = 'Stock Analysis';
                //     RunObject = report "Inventory - Transaction Detail";
                //     ApplicationArea = All;
                // }
                // action("Warehouse Bin List")
                // {
                //     Caption = 'Warehouse Bin List';
                //     RunObject = report "Warehouse Bin List";
                //     ApplicationArea = All;
                // }
            }
            group("Purchase Report")
            {
                Caption = 'Purchase Report';
                Visible = true;
                action("Purchase By Doc No.")
                {
                    Caption = 'Purchase By Doc No.';
                    ApplicationArea = All;
                    RunObject = report "Purchase By Doc No";
                }
                action("Detail Item Purchase Report")
                {
                    Caption = 'Detail Item Purchase Report';
                    ApplicationArea = All;
                    RunObject = report "Detailed Item Purchase Report";
                }
                action("Item Purchase Summary")
                {
                    Caption = 'Item Purchase Summary';
                    ApplicationArea = All;
                    RunObject = report "Inventory - Vendor Purchases";
                }
                action("PO Link Analysis")
                {
                    Caption = 'PO Link Analysis';
                    ApplicationArea = All;
                    RunObject = report "PO Link Analysis";
                }
                action("Vendor Master")
                {
                    Caption = 'Vendor Master';
                    ApplicationArea = All;
                    RunObject = report "Vendor - List";
                }
                action("GRN Report - Bayan Report")
                {
                    Caption = 'GRN Report - Bayan Report';
                    ApplicationArea = All;
                    RunObject = report "GRN Report";
                }
                action("IR Report")
                {
                    Caption = 'IR Report';
                    ApplicationArea = All;
                    RunObject = report "Vendor - Detail Trial Balance";
                }
            }
            group("Warehouse Report")
            {
                Caption = 'Warehouse Report';
                Visible = true;
                action("Inventory Report")
                {
                    Caption = 'Inventory Report';
                    ApplicationArea = All;
                    RunObject = report "Inventory Valuation";
                }
                action("Chassis Report")
                {
                    Caption = 'Chassis Report';
                    ApplicationArea = All;
                    RunObject = report "Chassis Report";
                }
                action("Item Master")
                {
                    Caption = 'Item Master';
                    ApplicationArea = All;
                    RunObject = report "Item Price List";
                }
                action("Warehouse Master")
                {
                    Caption = 'Warehouse Master';
                    ApplicationArea = All;
                    RunObject = report "Warehouse Master";
                }
                action("Stock Transfer")
                {
                    Caption = 'Stock Transfer';
                    ApplicationArea = All;
                    RunObject = report "Stock Transfer";
                }
                action("Stock Age Analysis")
                {
                    Caption = 'Stock Age Analysis';
                    ApplicationArea = All;
                    RunObject = report "Stock Ageing Analysis";
                }
                action("Stock Movement")
                {
                    Caption = 'Stock Movement';
                    ApplicationArea = All;
                    RunObject = report "Stock Movement";
                }
                action("Open Deliveries")
                {
                    Caption = 'Open Deliveries';
                    ApplicationArea = All;
                    RunObject = report "Open deliveries";
                }
                action("Bin Master")
                {
                    Caption = 'Bin Master';
                    ApplicationArea = All;
                    RunObject = report "Warehouse Bin List";
                }
                action("Stock Ledger")
                {
                    Caption = 'Stock Ledger';
                    ApplicationArea = All;
                    RunObject = report "Stock Ledger";
                }
                action("Stock Analysis")
                {
                    Caption = 'Stock Analysis';
                    ApplicationArea = All;
                    RunObject = report "Stock Analysis by Batch";
                }
                action("Stock Report")
                {
                    Caption = 'Stock Report';
                    ApplicationArea = All;
                    RunObject = report "Stock Balance By Warehouse";
                }
                action("Batch Analysis")
                {
                    Caption = 'Batch Analysis';
                    ApplicationArea = All;
                    RunObject = report "Batch Analysis";
                }
                action("Stock Sales and Receipt")
                {
                    Caption = 'Stock Sales and Receipt';
                    ApplicationArea = All;
                    RunObject = report "Stock Sales & Receipt";
                }
                action("Stock On Transit Report")
                {
                    Caption = 'Stock On Transit Report';
                    ApplicationArea = All;
                    RunObject = report "Stock On Transit";
                }
            }
        }
    }
}