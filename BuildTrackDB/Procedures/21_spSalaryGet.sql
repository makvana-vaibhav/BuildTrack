CREATE OR ALTER PROCEDURE dbo.spSalaryGet
    @WorkerId INT = NULL,
    @PaymentType NVARCHAR(10) = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SalaryId, s.WorkerId, w.FullName, s.PaymentDate, s.PaymentType, s.Amount, s.Notes,
           s.PaidByUserId, s.CreatedAt
    FROM dbo.Salary s
    JOIN dbo.Workers w ON w.WorkerId = s.WorkerId
    WHERE (@WorkerId IS NULL OR s.WorkerId = @WorkerId)
      AND (@PaymentType IS NULL OR s.PaymentType = @PaymentType)
      AND (@FromDate IS NULL OR s.PaymentDate >= @FromDate)
      AND (@ToDate IS NULL OR s.PaymentDate <= @ToDate)
    ORDER BY s.PaymentDate DESC, s.SalaryId DESC;
END
