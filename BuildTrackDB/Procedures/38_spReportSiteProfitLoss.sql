-- Profit & loss of each site.
--   Invoiced     = invoice amounts (before tax)
--   Labour       = worker day values marked at the site
--   SiteExpenses = expenses of the site that are not tied to a vehicle (material, transport...)
--   MachineCost  = vehicle usage charged to the site
--   Profit       = Invoiced - (Labour + SiteExpenses + MachineCost)
-- Leave the dates NULL for all time.
CREATE OR ALTER PROCEDURE dbo.spReportSiteProfitLoss
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT x.SiteId, x.SiteName, x.ClientName, x.Invoiced, x.Labour, x.SiteExpenses, x.MachineCost,
           x.Invoiced - (x.Labour + x.SiteExpenses + x.MachineCost) AS Profit
    FROM (
        SELECT s.SiteId, s.SiteName, c.ClientName,
            (SELECT ISNULL(SUM(i.Amount), 0) FROM dbo.Invoices i
              WHERE i.SiteId = s.SiteId AND (@FromDate IS NULL OR i.InvoiceDate >= @FromDate)
                AND (@ToDate IS NULL OR i.InvoiceDate <= @ToDate)) AS Invoiced,
            (SELECT ISNULL(SUM(dbo.fnDayWage(a.Status, a.DailyWage, a.OvertimeHours)), 0) FROM dbo.Attendance a
              WHERE a.SiteId = s.SiteId AND (@FromDate IS NULL OR a.AttendanceDate >= @FromDate)
                AND (@ToDate IS NULL OR a.AttendanceDate <= @ToDate)) AS Labour,
            (SELECT ISNULL(SUM(e.Amount), 0) FROM dbo.Expenses e
              WHERE e.SiteId = s.SiteId AND e.VehicleId IS NULL AND (@FromDate IS NULL OR e.ExpenseDate >= @FromDate)
                AND (@ToDate IS NULL OR e.ExpenseDate <= @ToDate)) AS SiteExpenses,
            (SELECT ISNULL(SUM(u.Amount), 0) FROM dbo.VehicleUsage u
              WHERE u.SiteId = s.SiteId AND (@FromDate IS NULL OR u.UsageDate >= @FromDate)
                AND (@ToDate IS NULL OR u.UsageDate <= @ToDate)) AS MachineCost
        FROM dbo.Sites s
        JOIN dbo.Clients c ON c.ClientId = s.ClientId
    ) x
    ORDER BY x.SiteName;
END
