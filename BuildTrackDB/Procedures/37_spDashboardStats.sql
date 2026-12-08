-- One row of numbers for the owner's dashboard cards.
CREATE OR ALTER PROCEDURE dbo.spDashboardStats
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @MonthStart DATE = DATEFROMPARTS(YEAR(@Today), MONTH(@Today), 1);

    SELECT
        (SELECT COUNT(*) FROM dbo.Sites WHERE Status = 'Active') AS ActiveSites,
        (SELECT COUNT(*) FROM dbo.Workers WHERE IsActive = 1) AS ActiveWorkers,
        (SELECT COUNT(*) FROM dbo.Attendance WHERE AttendanceDate = @Today AND Status <> 'Absent') AS WorkersPresentToday,
        (SELECT COUNT(*) FROM dbo.Vehicles WHERE IsActive = 1) AS ActiveVehicles,
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.Expenses WHERE ExpenseDate >= @MonthStart) AS ThisMonthExpenses,
        (SELECT ISNULL(SUM(TotalAmount), 0) FROM dbo.Invoices)
            - (SELECT ISNULL(SUM(Amount), 0) FROM dbo.ClientPayments) AS PendingPayments;
END
