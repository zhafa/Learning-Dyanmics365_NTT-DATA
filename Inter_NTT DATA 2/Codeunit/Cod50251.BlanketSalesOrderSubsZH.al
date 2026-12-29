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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", OnBeforeAutoReserve, '', false, false)]
    local procedure OnBeforeAutoReserve(var SalesLine: Record "Sales Line"; var TempSalesLine: Record "Sales Line" temporary; var IsHandled: Boolean)
    var
        QtyToReserve: decimal;
        ReservMgt: Codeunit "Reservation Management";
        FullAutoReservation: boolean;
        TargetQty: decimal;
        QtyToReserveBase: decimal;
    begin
        if IsHandled then
            exit;

        // Pengkondisian jenis - jenis line yang akan dibaca
        if (SalesLine.Type <> SalesLine.Type::Item) or (SalesLine."No." = '') or (SalesLine.Reserve = SalesLine.Reserve::Never) then begin
            exit;
        end;
        if not SalesLine."Soft Allocated" then
            exit;

        if SalesLine."Soft Allocated Qty." <= 0 then begin
            IsHandled := true;
            exit;
        end;

        SalesLine.CalcFields("Reserved Quantity");
        TargetQty := SalesLine."Soft Allocated Qty.";

        if SalesLine."Qty. to Ship" < TargetQty then begin
            TargetQty := SalesLine."Qty. to Ship";
        end;

        QtyToReserve := CalculateQtyToReserve(TargetQty, abs(SalesLine."Reserved Quantity"));

        if QtyToReserve <= 0 then begin
            IsHandled := true;
            exit;
        end;

        QtyToReserveBase := QtyToReserve * SalesLine."Qty. per Unit of Measure";

        SalesLine.TestField("Shipment Date");
        ReservMgt.SetReservSource(SalesLine);
        ReservMgt.AutoReserve(FullAutoReservation, '', SalesLine."Shipment Date", QtyToReserve, QtyToReserveBase);
        Message('Additional Quantity: %1', QtyToReserve); // janlup di hapus rel

        SalesLine.Find();
        if not FullAutoReservation then begin
            TempSalesLine.TransferFields(SalesLine);
            TempSalesLine.insert();
        end;
        IsHandled := true;
    end;



    local procedure CalculateQtyToReserve(TargetQty: Decimal; ReservedQty: Decimal): Decimal
    var
        QtyToReserve: Decimal;
    begin
        QtyToReserve := TargetQty - ReservedQty;

        if QtyToReserve <= 0 then
            exit(0);

        exit(QtyToReserve);

    end;
}
