tableextension 50250 SalesLineEXT_ZH extends "Sales Line"
{
    fields
    {
        field(50250; "Soft Allocated"; Boolean)
        {
            Caption = 'Soft Allocated';
            DataClassification = CustomerContent;
            editable = false;
        }
        field(50251; "Soft Allocated Qty."; Decimal)
        {
            Caption = 'Soft Allocated Qty.';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
            MinValue = 0;

            trigger OnValidate()
            begin
                UpdateSoftAllocated();
            end;
        }

        modify(Quantity)
        {

            trigger OnAfterValidate()
            begin
                UpdateSoftAllocated();
            end;
        }

    }

    local procedure UpdateSoftAllocated()
    var
        InvalidMsg: Label 'Soft allocated quantity %1 cannot exceed quantity %2.';
    begin
        // user masih mengisi, belum bisa dinilai
        if (Quantity = 0) or ("Soft Allocated Qty." = 0) then begin
            "Soft Allocated" := false;
            exit;
        end;
        // Soft allocated = soft allocated qty kurang dari sama terhadap quantity
        "Soft Allocated" := "Soft Allocated Qty." <= Quantity;
        if not "Soft Allocated" then
            Message(InvalidMsg, "Soft Allocated Qty.", Quantity);
    end;
}


