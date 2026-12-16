pageextension 50251 BlanketSalesOrderSubFormEXT_ZH extends "Blanket Sales Order Subform"
{
       layout
    {

        addAfter(Quantity)
        {
            field("Soft Allocated"; Rec."Soft Allocated")
            {
                ApplicationArea = all;
                Tooltip = 'Specifies whether the item or quantity is soft allocated for this order.';
                Editable = false;
            }
            field("Soft Allocated Qty."; Rec."Soft Allocated Qty.")
            {
                ApplicationArea = all;
                Tooltip = 'Specifies the quantity of the item that has been soft allocated.';
            }
        }
    }
}
