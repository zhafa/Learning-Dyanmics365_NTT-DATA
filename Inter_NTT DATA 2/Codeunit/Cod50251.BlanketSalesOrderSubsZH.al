codeunit 50251 BlanketSalesOrderSubs_ZH
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", OnAfterInsertSalesOrderLine, '', false, false)]
    local procedure "Blanket Sales Order to Order_OnAfterInsertSalesOrderLine"(
        var SalesOrderLine: Record "Sales Line"; 
        SalesOrderHeader: Record "Sales Header"; 
        BlanketOrderSalesLine: Record "Sales Line"; 
        BlanketOrderSalesHeader: Record "Sales Header")
    begin
        if BlanketOrderSalesLine."Soft Allocated" = false then
        exit;

        SalesOrderLine."Soft Allocated" := BlanketOrderSalesLine."Soft Allocated";
        SalesOrderLine."Soft Allocated Qty." := BlanketOrderSalesLine."Soft Allocated Qty.";
        SalesOrderLine.Modify();

    end;
}
