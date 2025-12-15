/*
    ------------------------------------------------------------------------------
    Report: Inventory Match Report (50130)
    ------------------------------------------------------------------------------
    Purpose:
        This report is designed to reconcile discrepancies between the physical 
        inventory records (stored in the PhyInventory table) and the system-recorded 
        inventory based on serial numbers from item ledger entries.

    Description:
        - Processes each item filtered via the request page.
        - For each item:
            • Fetches physical inventory data (serial numbers and locations).
            • Retrieves system data using item tracing logic.
            • Compares serial numbers and location information to determine if 
              adjustments are needed.

        - Generates entries in the ItemTracibilityJournalLine table as follows:
            • Transfer Adjustment:
                - Same serial number found but at a different location.
            • No Adjustment:
                - Serial number and location both match.
            • Positive Adjustment:
                - Found in physical inventory but missing in system.
            • Negative Adjustment:
                - Found in system but missing in physical inventory.

    Use Case:
        - After a physical stock count, use this report to:
            • Validate and reconcile inventory accuracy.
            • Identify and resolve missing, extra, or misplaced serialized items.
            • Generate suggested adjustments for warehouse correction.

    Key Tables Involved:
        - Item
        - PhyInventory
        - Item Tracing Buffer (temporary)
        - ItemTracibilityJournalLine

    Notes:
        - This report is ProcessingOnly and does not generate a printable layout.
        - Ideal for internal warehouse audit and reconciliation processes.

    ------------------------------------------------------------------------------
*/

report 50130 "Inventory Match Report"
{
    UsageCategory = ReportsAndAnalysis;
    Caption = 'Inventory Match';
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; Item)
        {
            RequestFilterFields = "No.";
            column(No_; "No.") { }
            trigger OnAfterGetRecord()
            begin
                //Skip items with no physical inventory entries
                Clear(PhyInv2);
                // PhyInv2.SetFilter("Item No", "No.");
                // if PhyInv2.Count = 0 then CurrReport.Skip();
                // Get system serial number records for item
                LoadSystemSerialInventory();
                // Compare physical and system inventory and insert into journal lines
                SetDataInItemJournalLine(Item."No.");
                SetDataInItemJournalLineforLot(Item."No.");
            end;

            trigger OnPreDataItem()
            var
                ItemTracJouLine: Record "Item Traceability Journal Line";
            begin
                // Clear previous tracking journal lines before processing new data
                if DeleteExistingLines then
                    ItemTracJouLine.DeleteAll();

                if selectedItem <> '' then begin
                    Item.SetRange("No.", selectedItem);
                end;
            end;
        }
    }


    requestpage
    {
        SaveValues = true;
        AboutTitle = 'Inventory Reconciliation';
        AboutText = 'Matches item ledger entries with physical inventory data to identify and resolve discrepancies.';
        layout
        {
            area(Content)
            {
                field(LocationFilter; LocationFilter)
                {
                    Caption = 'Location';
                    ApplicationArea = All;
                    TableRelation = Location.Code;
                    LookupPageId = "Location List";

                    trigger OnValidate()
                    var
                        PhyInvDoc: Record "Physical Inventory Document No";
                    begin
                        // Only block user if DocumentNo already exists
                        if (DocumentNo <> '') then begin
                            PhyInvDoc.Reset();
                            if PhyInvDoc.Get(DocumentNo) then begin
                                if LocationFilter <> PhyInvDoc."Location Code" then begin
                                    Error('Cannot change Location when Document No. %1 is already selected for Location %2.', DocumentNo, PhyInvDoc."Location Code");
                                end;
                            end;
                        end;
                    end;
                }

                field(DeleteExistingLines; DeleteExistingLines)
                {
                    Caption = 'Delete Existing Lines';
                    ApplicationArea = All;
                    ToolTip = 'It will delete all existing traceability lines';
                }

                field(DocumentNo; DocumentNo)
                {
                    Caption = 'Document No.';
                    ApplicationArea = All;
                    TableRelation = "Physical Inventory Document No";
                    LookupPageId = "Physical Inventory Document No";

                    trigger OnValidate()
                    var
                        PhyInvDoc: Record "Physical Inventory Document No";
                    begin
                        // Only throw error if user had manually set Location first
                        PhyInvDoc.Reset();
                        if PhyInvDoc.Get(DocumentNo) then begin
                            LocationFilter := PhyInvDoc."Location Code";

                            selectedItem := PhyInvDoc."Item No";
                            // if PhyInvDoc."Item No" <> '' then begin
                            // end;
                            // Item.SetRange("No.", selectedItem);
                        end;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            DeleteExistingLines := true;
        end;
    }

    // Retrieves system serial number entries using tracing management
    local procedure LoadSystemSerialInventory()
    begin
        ItemTracingMGT.FindRecords(TempTrackEntry, TempTrackEntry2, '', '', '', Item."No.", '', TraceMethod2::"Usage->Origin", ShowComponents2::"Item-tracked Only");
    end;
    // Compares physical and system inventory, and inserts appropriate adjustment lines
    local procedure SetDataInItemJournalLine(var ItemNo: Code[20])
    var
        BinCode: Code[20];
    begin
        Clear(PhyInv);
        PhyInv.SetFilter("Item No", ItemNo);
        PhyInv.SetFilter("Location Code", LocationFilter); //Location filter applied on physical inventory
        PhyInv.SetFilter("Document No", DocumentNoFilter);
        PhyInv.SetFilter("Serial No", '<>%1', '');
        if PhyInv.FindSet() then begin
            repeat
                TempTrackEntry2.Reset();
                TempTrackEntry2.SetCurrentKey("Line No.");
                TempTrackEntry2.SetFilter("Serial No.", PhyInv."Serial No");
                // Case: Serial number exists in both physical and system records
                if TempTrackEntry2.FindSet() then begin
                    Clear(BinCode);
                    BinCode := GetBin(TempTrackEntry2);         //Fetch bin code on which item with serial no is available in system inventory
                    if TempTrackEntry2."Location Code" <> PhyInv."Location Code" then begin
                        // Case: Serial number exists at different locations – Transfer adjustment required
                        if TempTrackEntry2.Quantity > 0 then begin
                            ItemTracJournalLine.Init();
                            ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                            ItemTracJournalLine."Posting date" := Today();
                            ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::Transfer;
                            ItemTracJournalLine."Item No" := PhyInv."Item No";
                            ItemTracJournalLine.Description := PhyInv.Description;
                            ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                            ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                            ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                            ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                            ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                            ItemTracJournalLine."Sys Bin Code" := BinCode;
                            ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                            ItemTracJournalLine."Sys Quantity" := TempTrackEntry2.Quantity;
                            ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                            ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                            ItemTracJournalLine."User ID" := PhyInv."User ID";
                            ItemTracJournalLine."Document No" := PhyInv."Document No";
                            ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                            ItemTracJournalLine.Apply := false;
                            ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                            ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                            ItemTracJournalLine.Insert();
                        end
                        else if TempTrackEntry2."Remaining Quantity" = 0 then begin
                            ItemTracJournalLine.Init();
                            ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                            ItemTracJournalLine."Posting date" := Today();
                            ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::PositiveAdjustment;
                            ItemTracJournalLine."Item No" := PhyInv."Item No";
                            ItemTracJournalLine.Description := PhyInv.Description;
                            ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                            ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                            ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                            ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                            ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                            ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                            ItemTracJournalLine."User ID" := PhyInv."User ID";
                            ItemTracJournalLine."Document No" := PhyInv."Document No";
                            ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                            ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                            ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                            ItemTracJournalLine.Apply := false;
                            ItemTracJournalLine.Insert();
                        end;
                    end
                    else if TempTrackEntry2."Remaining Quantity" = 0 then begin
                        ItemTracJournalLine.Init();
                        ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                        ItemTracJournalLine."Posting date" := Today();
                        ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::PositiveAdjustment;
                        ItemTracJournalLine."Item No" := PhyInv."Item No";
                        ItemTracJournalLine.Description := PhyInv.Description;
                        ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                        ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                        ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                        ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                        ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                        ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                        ItemTracJournalLine."User ID" := PhyInv."User ID";
                        ItemTracJournalLine."Document No" := PhyInv."Document No";
                        ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                        ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                        ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                        ItemTracJournalLine.Apply := false;
                        ItemTracJournalLine.Insert();
                    end
                    else if BinCode <> PhyInv."Bin Code" then begin
                        if TempTrackEntry2.Quantity > 0 then begin
                            ItemTracJournalLine.Init();
                            ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                            ItemTracJournalLine."Posting date" := Today();
                            ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::Transfer;
                            ItemTracJournalLine."Item No" := PhyInv."Item No";
                            ItemTracJournalLine.Description := PhyInv.Description;
                            ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                            ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                            ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                            ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                            ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                            ItemTracJournalLine."Sys Bin Code" := BinCode;
                            ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                            ItemTracJournalLine."Sys Quantity" := TempTrackEntry2.Quantity;
                            ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                            ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                            ItemTracJournalLine."User ID" := PhyInv."User ID";
                            ItemTracJournalLine."Document No" := PhyInv."Document No";
                            ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                            ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                            ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                            ItemTracJournalLine.Apply := false;
                            ItemTracJournalLine.Insert();
                        end;
                    end
                    else begin
                        // Case: Serial number matches and is at the same location – No adjustment needed
                        ItemTracJournalLine.Init();
                        ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                        ItemTracJournalLine."Posting date" := Today();
                        ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::NoAdjustment;
                        ItemTracJournalLine."Item No" := PhyInv."Item No";
                        ItemTracJournalLine.Description := PhyInv.Description;
                        ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                        ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                        ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                        ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                        ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                        ItemTracJournalLine."Sys Bin Code" := BinCode;
                        ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                        ItemTracJournalLine."Sys Quantity" := TempTrackEntry2.Quantity;
                        ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                        ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                        ItemTracJournalLine."User ID" := PhyInv."User ID";
                        ItemTracJournalLine."Document No" := PhyInv."Document No";
                        ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                        ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                        ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                        ItemTracJournalLine.Apply := true;
                        ItemTracJournalLine.Applied := true;
                        ItemTracJournalLine.Insert();
                    end;
                end
                else begin
                    // Case: Serial number found in physical inventory but not in system – Positive adjustment required
                    ItemTracJournalLine.Init();
                    ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                    ItemTracJournalLine."Posting date" := Today();
                    ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::PositiveAdjustment;
                    ItemTracJournalLine."Item No" := PhyInv."Item No";
                    ItemTracJournalLine.Description := PhyInv.Description;
                    ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                    ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                    ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                    ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                    ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                    ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                    ItemTracJournalLine."User ID" := PhyInv."User ID";
                    ItemTracJournalLine."Document No" := PhyInv."Document No";
                    ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                    ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                    ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                    ItemTracJournalLine.Apply := false;
                    ItemTracJournalLine.Insert();
                end;
            until PhyInv.Next() = 0;
        end;

        // Process system entries not found in physical inventory
        Clear(TempTrackEntry2);
        //Applied location filter on system inventory
        TempTrackEntry2.SetFilter("Item No.", ItemNo);
        TempTrackEntry2.SetFilter("Location Code", LocationFilter);
        if TempTrackEntry2.FindSet() then begin
            repeat
                Clear(PhyInv);
                PhyInv.SetFilter("Serial No", TempTrackEntry2."Serial No.");
                if not PhyInv.FindSet() then begin
                    // Case: Serial number exists in system but not in physical – Negative adjustment required
                    if TempTrackEntry2."Remaining Quantity" > 0 then begin
                        BinCode := GetBin(TempTrackEntry2);         //Fetch bin code on which item with serial no is available in system inventory
                        ItemTracJournalLine.Init();
                        ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                        ItemTracJournalLine."Posting date" := Today();
                        ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::NegativeAdjustment;
                        ItemTracJournalLine."Item No" := TempTrackEntry2."Item No.";
                        ItemTracJournalLine.Description := Item.Description;
                        if Item."Unit Cost" <> 0 then
                            ItemTracJournalLine."Unit Cost" := Item."Unit Cost"
                        else
                            ItemTracJournalLine."Unit Cost" := Item."Last Direct Cost";
                        ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                        ItemTracJournalLine."Sys Bin Code" := BinCode;
                        ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                        ItemTracJournalLine."Sys Quantity" := TempTrackEntry2.Quantity;
                        ItemTracJournalLine.Apply := false;
                        ItemTracJournalLine.Insert();
                    end;
                end;
            until TempTrackEntry2.Next() = 0;
        end;
    end;

    // Retrieves the last entry number from the adjustment journal
    local procedure GetLastEntryNo(): Integer
    var
        itemtracjour: Record "Item Traceability Journal Line";
    begin
        itemtracjour.SetCurrentKey(EntryNo);
        itemtracjour.SetAscending(EntryNo, false);
        if itemtracjour.FindFirst() then exit(itemtracjour.EntryNo) else exit(0);
    end;

    //Get Bins for serial no from warehouse entry
    local procedure GetBin(rec: Record "Item Tracing Buffer" temporary): Code[20]
    var
        Bincode: Code[20];
    begin
        Bincode := '';
        if Location.BinMandatory(rec."Location Code") then begin
            WarehouseEntry.SetFilter("Item No.", rec."Item No.");
            WarehouseEntry.SetFilter("Location Code", rec."Location Code");
            WarehouseEntry.SetFilter("Serial No.", rec."Serial No.");
            if WarehouseEntry.FindSet() then begin
                WarehouseEntry.CalcSums(Quantity);
                if WarehouseEntry.Quantity > 0 then begin
                    WarehouseEntry.SetCurrentKey("Entry No.");
                    WarehouseEntry.SetAscending("Entry No.", false);
                    WarehouseEntry.FindFirst();
                    Bincode := WarehouseEntry."Bin Code";
                end;
            end;
        end;
        exit(Bincode);
    end;

    local procedure SetDataInItemJournalLineforLot(var ItemNo: Code[20])
    var
        BinCode: Code[20];
        ItemLedEntry: Record "Item Ledger Entry";
        SysQty: Decimal;
    begin
        Clear(PhyInv);
        PhyInv.SetFilter("Item No", ItemNo);
        PhyInv.SetFilter("Location Code", LocationFilter); //Location filter applied on physical inventory
        PhyInv.SetFilter("Document No", DocumentNoFilter);
        PhyInv.SetFilter("Lot No.", '<>%1', '');
        if PhyInv.FindSet() then begin
            repeat
                ItemLedEntry.Reset();
                SysQty := 0;
                ItemLedEntry.SetFilter("Location Code", PhyInv."Location Code");
                ItemLedEntry.SetFilter("Item No.", PhyInv."Item No");
                ItemLedEntry.SetFilter("Lot No.", PhyInv."Lot No.");
                if ItemLedEntry.FindSet() then begin
                    repeat
                        SysQty += ItemLedEntry."Remaining Quantity";
                    until ItemLedEntry.Next() = 0;
                end;
                //Positive adjustment if physical quantity is greater than system quantity
                if SysQty < PhyInv.Quantity then begin
                    ItemTracJournalLine.Init();
                    ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                    ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                    ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::PositiveAdjustment;
                    ItemTracJournalLine."Item No" := PhyInv."Item No";
                    ItemTracJournalLine.Description := PhyInv.Description;
                    ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                    ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                    ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                    ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                    ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                    ItemTracJournalLine."Sys Bin Code" := BinCode;
                    ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                    ItemTracJournalLine."Sys Quantity" := SysQty;
                    ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                    ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                    ItemTracJournalLine."User ID" := PhyInv."User ID";
                    ItemTracJournalLine."Document No" := PhyInv."Document No";
                    ItemTracJournalLine.Apply := false;
                    ItemTracJournalLine."Lot No." := PhyInv."Lot No.";
                    ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                    ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                    ItemTracJournalLine.Insert();
                end
                //Negative adjustment if system quantity is grater than physical quantity
                else if SysQty > PhyInv.Quantity then begin
                    ItemTracJournalLine.Init();
                    ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                    ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                    ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::NegativeAdjustment;
                    ItemTracJournalLine."Item No" := PhyInv."Item No";
                    ItemTracJournalLine.Description := PhyInv.Description;
                    ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                    ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                    ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                    ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                    ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                    ItemTracJournalLine."Sys Bin Code" := BinCode;
                    ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                    ItemTracJournalLine."Sys Quantity" := SysQty;
                    ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                    ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                    ItemTracJournalLine."User ID" := PhyInv."User ID";
                    ItemTracJournalLine."Document No" := PhyInv."Document No";
                    ItemTracJournalLine.Apply := false;
                    ItemTracJournalLine."Lot No." := PhyInv."Lot No.";
                    ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                    ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                    ItemTracJournalLine.Insert();
                end
                else begin
                    ItemTracJournalLine.Init();
                    ItemTracJournalLine.EntryNo := GetLastEntryNo() + 1;
                    ItemTracJournalLine."Posting date" := PhyInv."Creation Date";
                    ItemTracJournalLine."Adjustment Type" := ItemTracJournalLine."Adjustment Type"::NoAdjustment;
                    ItemTracJournalLine."Item No" := PhyInv."Item No";
                    ItemTracJournalLine.Description := PhyInv.Description;
                    ItemTracJournalLine."Phy Location Code" := PhyInv."Location Code";
                    ItemTracJournalLine."Phy Bin Code" := PhyInv."Bin Code";
                    ItemTracJournalLine."Phy Serial No" := PhyInv."Serial No";
                    ItemTracJournalLine."Phy Quantity" := PhyInv.Quantity;
                    ItemTracJournalLine."Sys Location Code" := TempTrackEntry2."Location Code";
                    ItemTracJournalLine."Sys Bin Code" := BinCode;
                    ItemTracJournalLine."Sys Serial No" := TempTrackEntry2."Serial No.";
                    ItemTracJournalLine."Sys Quantity" := SysQty;
                    ItemTracJournalLine."Item Category Code" := PhyInv."Item Category Code";
                    ItemTracJournalLine."Unit Cost" := PhyInv."Unit Cost";
                    ItemTracJournalLine."User ID" := PhyInv."User ID";
                    ItemTracJournalLine."Document No" := PhyInv."Document No";
                    ItemTracJournalLine."Lot No." := PhyInv."Lot No.";
                    ItemTracJournalLine.Apply := true;
                    ItemTracJournalLine.Applied := true;
                    ItemTracJournalLine."Batch No." := PhyInv."Batch No.";
                    ItemTracJournalLine."Mfg. Date" := PhyInv."Mfg. Date";
                    ItemTracJournalLine.Insert();
                end;
            until PhyInv.Next() = 0;
        end;
    end;

    var
        TraceMethod2: Option "Origin->Usage","Usage->Origin";
        ShowComponents2: Option No,"Item-tracked Only",All;
        TempTrackEntry: Record "Item Tracing Buffer" temporary;
        TempTrackEntry2: Record "Item Tracing Buffer" temporary;
        ItemTracingMGT: Codeunit "Item Tracing Mgt.";
        ItemTracJournalLine: Record "Item Traceability Journal Line";
        PhyInv: Record PhyInventory;
        PhyInv2: Record PhyInventory;
        Location: Record Location;
        LocationFilter: Text;
        DocumentNoFilter: Code[20];
        WarehouseEntry: Record "Warehouse Entry";
        DeleteExistingLines: Boolean;
        DocumentNo: Code[20];
        selectedItem: Code[20];
        IsSystemSettingLocation: Boolean;
}