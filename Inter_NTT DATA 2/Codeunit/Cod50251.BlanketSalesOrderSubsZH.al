codeunit 50251 BlanketSalesOrderSubs_ZH
{
    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", OnAfterInsertSalesOrderLine, '', false, false)]
    // local procedure "Blanket Sales Order to Order_OnAfterInsertSalesOrderLine"(
    //     var SalesOrderLine: Record "Sales Line";
    //     SalesOrderHeader: Record "Sales Header";
    //     BlanketOrderSalesLine: Record "Sales Line";
    //     BlanketOrderSalesHeader: Record "Sales Header")
    // begin
    //     if BlanketOrderSalesLine."Soft Allocated" = false then
    //         exit;

    //     SalesOrderLine."Soft Allocated" := BlanketOrderSalesLine."Soft Allocated";
    //     SalesOrderLine."Soft Allocated Qty." := BlanketOrderSalesLine."Soft Allocated Qty.";
    //     SalesOrderLine.Modify();
    // end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", OnBeforeSalesOrderLineValidateQuantity, '', false, false)]
    local procedure OnBeforeSalesOrderLineValidateQuantity(var SalesOrderLine: Record "Sales Line"; BlanketOrderSalesLine: Record "Sales Line"; var IsHandled: Boolean)
    var
        AllocatedQty: Decimal;
    begin
        if IsHandled then
            exit;
        if not BlanketOrderSalesLine."Soft Allocated" then
            exit;

        AllocatedQty := BlanketOrderSalesLine."Soft Allocated Qty.";
        if BlanketOrderSalesLine."Qty. to Ship" < AllocatedQty then
            AllocatedQty := BlanketOrderSalesLine."Qty. to Ship";
        SalesOrderLine."Soft Allocated Qty." := AllocatedQty;
        SalesOrderLine."Soft Allocated" := AllocatedQty > 0;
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

        SalesLine.Find();
        if not FullAutoReservation then begin
            TempSalesLine.TransferFields(SalesLine);
            TempSalesLine.insert();
        end;
        IsHandled := true;
    end;

    // Membuat Procedure Untuk Pengurangan Nilai Soft Allocated 
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Blanket Sales Order to Order", OnRunOnBeforeValidateBlanketOrderSalesLineQtytoShip, '', false, false)]
    local procedure OnRunOnBeforeValidateBlanketOrderSalesLineQtytoShip(var BlanketOrderSalesLine: Record "Sales Line"; SalesOrderLine: Record "Sales Line"; SalesOrderHeader: Record "Sales Header"; BlanketOrderSalesHeader: Record "Sales Header"; var IsHandled: Boolean)
    var
        RemainingQty: decimal;
    begin
        // pengecekan IsHandled Status
        if IsHandled then
            exit;

        // pengecekan ketika Soft Allocated bernilai false keluar dari procedure
        if not BlanketOrderSalesLine."Soft Allocated" then
            exit;

        // pengecekan item pada baris soft allocated mana yang dimaksud
        if not SalesOrderLine.Get(SalesOrderLine."Document Type", SalesOrderLine."Document No.", SalesOrderLine."Line No.") then
            exit;

        if (SalesOrderLine."Blanket Order No." <> BlanketOrderSalesLine."Document No.") or (SalesOrderLine."Blanket Order Line No." <> BlanketOrderSalesLine."Line No.") then
            exit;
        if SalesOrderLine.Quantity <= 0 then
            exit;

        // Rumus perhitungan RemainingQty
        RemainingQty := BlanketOrderSalesLine."Soft Allocated Qty." - SalesOrderLine.Quantity;

        // Pengkondisian RemainingQty tidak boleh memiliki hasil minus (-) dan perubahan status menjadi False
        if RemainingQty <= 0 then begin
            RemainingQty := 0;
            BlanketOrderSalesLine."Soft Allocated" := false;
        end;

        BlanketOrderSalesLine."Soft Allocated Qty." := RemainingQty;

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
