-- Supervisor / driver: pass @AddedByUserId to see only what they entered.
CREATE OR ALTER PROCEDURE dbo.spExpensesGet
    @ExpenseId INT = NULL,
    @SiteId INT = NULL,
    @VehicleId INT = NULL,
    @ExpenseCategoryId INT = NULL,
    @AddedByUserId INT = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.ExpenseId, e.ExpenseCategoryId, c.CategoryName, e.ExpenseDate, e.Amount,
           e.SiteId, s.SiteName, e.VehicleId, v.VehicleNumber, e.FuelLitres, e.Notes, e.BillPhotoPath,
           e.AddedByUserId, e.CreatedAt
    FROM dbo.Expenses e
    JOIN dbo.ExpenseCategoryMaster c ON c.ExpenseCategoryId = e.ExpenseCategoryId
    LEFT JOIN dbo.Sites s ON s.SiteId = e.SiteId
    LEFT JOIN dbo.Vehicles v ON v.VehicleId = e.VehicleId
    WHERE (@ExpenseId IS NULL OR e.ExpenseId = @ExpenseId)
      AND (@SiteId IS NULL OR e.SiteId = @SiteId)
      AND (@VehicleId IS NULL OR e.VehicleId = @VehicleId)
      AND (@ExpenseCategoryId IS NULL OR e.ExpenseCategoryId = @ExpenseCategoryId)
      AND (@AddedByUserId IS NULL OR e.AddedByUserId = @AddedByUserId)
      AND (@FromDate IS NULL OR e.ExpenseDate >= @FromDate)
      AND (@ToDate IS NULL OR e.ExpenseDate <= @ToDate)
    ORDER BY e.ExpenseDate DESC, e.ExpenseId DESC;
END
