page 50209 LoanHistory_ZH
{
    ApplicationArea = All;
    Caption = 'Loan History';
    PageType = List;
    SourceTable = PostedLoanLine_ZH;
    // UsageCategory = Lists; tidak tampil di tell me
    Editable = false;
    
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Specifies the value of the Document No. field.';
                }                
                field("Employee History No."; Rec."Employee History No.")
                {
                    ToolTip = 'Specifies the value of the Employee field.';
                }
                field("Loan Date History"; Rec."Loan Date History")
                {
                    ToolTip = 'Specifies the value of the Loan Date field.';
                }
                field("Return Date History"; Rec."Return Date History")
                {
                    ToolTip = 'Specifies the value of the Return Date field.';
                }                
                field("Condition on Loan"; Rec."Condition on Loan")
                {
                    ToolTip = 'Specifies the condition of the equipment at the time it is loaned.';
                }
            }
        }
    }
}
