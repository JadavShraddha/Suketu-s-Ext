codeunit 50300 "Report Handler"
{
    // [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, OnAfterSubstituteReport, '', false, false)]
    // local procedure OnSubstituteReport(ReportId: Integer; var NewReportId: Integer)
    // begin
    //     if ReportId = Report::"Inventory Valuation" then
    //         NewReportId := Report::"Inventory Valuation Custom";
    // end;

    procedure CreateItemCategoryFilter(Filter: Text): Text
    var
        ItemCategoryCode: Record "Item Category";
        Element: Text;
    begin
        ItemCategoryCode.SetFilter(Code, Filter);
        if ItemCategoryCode.FindSet() then
            repeat
                // ItemFilter += '|' + ItemCategoryCode.Code;

                if not ItemFilterList.Contains(ItemCategoryCode.Code) then
                    ItemFilterList.Add(ItemCategoryCode.Code);

                FindChildCategories(ItemCategoryCode);
            until ItemCategoryCode.Next() = 0;

        ItemFilter := '';
        foreach Element in ItemFilterList do
            ItemFilter += '|' + Element;
        exit(ItemFilter);
    end;

    local procedure FindChildCategories(ItemCategoryCode: Record "Item Category")
    var
        ItemCategoryCode2: Record "Item Category";
    begin
        ItemCategoryCode2.SetFilter("Parent Category", ItemCategoryCode.Code);
        if ItemCategoryCode2.FindSet() then
            repeat
                // ItemFilter += '|' + ItemCategoryCode2.Code;
                if not ItemFilterList.Contains(ItemCategoryCode2.Code) then
                    ItemFilterList.Add(ItemCategoryCode2.Code);

                FindChildCategories(ItemCategoryCode2);
            until ItemCategoryCode2.Next() = 0;
    end;

    var
        ItemFilter: Text;
        ItemFilterList: List of [Text];
}