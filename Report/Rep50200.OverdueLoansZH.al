report 50200 OverdueLoans_ZH
{
    ApplicationArea = All;
    Caption = 'Overdue Loan';
    UsageCategory = ReportsAndAnalysis;
    // Bisa juga pakai 'WordLayout', 'DefaultLayout (RDLC,EXCEL,WORD)'
    DefaultRenderingLayout = Overdueword;


    dataset
    {
        dataitem(LoanHeader_ZH; LoanHeader_ZH)
        {
            RequestFilterFields = Employee, "Expected Return Date";

            column(No; "No.")
            {
                IncludeCaption = true;
            }
            column(Employee; Employee)
            {
                IncludeCaption = true;
            }
            column(LoanDate; LoanDate)
            {
                IncludeCaption = true;
            }
            column(ExpectedReturnDate; "Expected Return Date")
            {
                IncludeCaption = true;
            }
            // Engga dipakai karena pasti kosong
            // column(ActualReturnDate; "Actual Return Date")
            // {
            //      IncludeCaption = true;
            // }
            trigger OnPreDataItem()

            begin
                FilterGroup(2);
                SetRange(Status, Status::Released);
                SetFilter("Expected Return Date", '<>%1&<%2', 0D, WorkDate());
                FilterGroup(0);

            end;
        }
    }
    rendering
    {
        layout(Overdueword)
        {
            Type = Word;
            LayoutFile = './Report/Report_Overdueword.docx';
        }
    }
}
