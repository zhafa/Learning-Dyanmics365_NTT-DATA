codeunit 50250 ValidationQuantityEXT_ZH
{
    // TableNo = "Sales Line";

    // Debug Flag 
    local procedure IsDebugEnabled(): Boolean
    begin
        exit(false); //false = mematikan debug | true = menyalakan debug
    end;

    // Validasi pembaharuan input quantity terbaru user 
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent, 'Quantity', false, false)]
    local procedure OnAfterValidateEventQuantity(var Rec: Record "Sales Line")
    begin
        CheckStockWarning(Rec);
    end;

    // Validasi pembaharuan input location terbaru user
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent, 'Location Code', false, false)]
    local procedure OnAfterValidateEventLocation(var Rec: Record "Sales Line")
    begin
        CheckStockWarning(Rec);
    end;

    // Validasi pembaharuan input variant barang terbaru user
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent , 'Variant Code', false, false)]
    local procedure OnAfterValidateEventVariantCode(var Rec: Record "Sales Line")
    begin
        CheckStockWarning(Rec);
    end;

    local procedure CheckStockWarning(var Rec: Record "Sales Line")
    var
        item: Record item;
        StockWarningMsg: Label 'Warning: The entered quantity (%1) exceeds the available inventory (%2) for item %3.';
        DebugFlag: Label 'Debug: item %1, location %2, variant %3, quantity (base) %4, inventory %5';
    begin
        // Lewati record sementara, karena hanya salinan di memori
        if (Rec.IsTemporary) then
            exit;
        // // Proses hanya baris bertipe Item yang nomornya sudah terisi.
        if (Rec.Type <> Rec.Type::Item) or (Rec."No." = '') then
            exit;
        // Proses hanya dokumen order. quote dan invoice dilewati.
        if (Rec."Document Type" <> Rec."Document Type"::Order) then
            exit;
        // Cari barang di table item. hasilnya true kalau barangnya ketemu
        if item.Get(Rec."No.") then begin
        
            // filter lokasi dan variant 
            item.SetRange(item."Location Filter", Rec."Location Code");
            item.SetRange(item."Variant Filter", Rec."Variant Code");

            // Gunakan calcfields karena inventory itu flowfield
            // hitung dulu dengan CalcFields, kalau tidak nilainya selalu 0
            item.CalcFields(Inventory);

            // Debug Flag
            if IsDebugEnabled() then
                Message(DebugFlag, Rec."No.", Rec."Location Code", Rec."Variant Code", Rec."Quantity (Base)", item.Inventory);

            // Quantity (Base) memakai satuan dasar, sama seperti stok di table Item
            if Rec."Quantity (Base)" > item.Inventory then
                Message(StockWarningMsg, Rec."Quantity (Base)", item.Inventory, Rec."No.");
        end;
    end;
}
