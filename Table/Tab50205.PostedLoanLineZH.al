table 50205 PostedLoanLine_ZH
{
    Caption = 'Posted Loan Line';
    DataClassification = CustomerContent;
    
    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(2;"Line No.";Integer)
        {
            Caption = 'Line No.';
        }
        field(3; EquipmentCode; Code[20])
        {
            Caption = 'Equipment Code';
        }
        field(4; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(5; "Condition on Loan"; Enum "EquipmentCondition_ZH")
        {
            Caption = 'Condition on Loan';
        }
        field(10; "Employee History No."; Code[20] )
        {
            Caption = 'Employee';
            FieldClass = FlowField;
            CalcFormula = lookup(PostedLoanHeader_ZH."Employee" where ("No." = field("Document No.")));
            Editable = false;
        }
        field(11; "Loan Date History"; Date )
        {
            Caption = 'Loan Date';
            FieldClass = FlowField;
            CalcFormula = lookup(PostedLoanHeader_ZH.LoanDate where ("No." = field("Document No.")));
            Editable = false;
        }
        field(12; "Return Date History"; Date )
        {
            Caption = 'Return Date';
            FieldClass = FlowField;
            CalcFormula = lookup(PostedLoanHeader_ZH."Actual Return Date" where ("No." = field("Document No.")));
            Editable = false;
        }
    }
    keys
    {
        key(PK; "Document No.","Line No.")
        {
            Clustered = true;
        }
    }
}
