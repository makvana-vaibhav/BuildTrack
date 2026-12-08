-- Report: profit or loss of every site.
-- Profit = Invoiced - (Labour + Site expenses + Machine cost)
-- Dates are optional. NULL = all time.
CREATE OR ALTER PROCEDURE dbo.spReportSiteProfitLoss
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- No dates given = take everything
    SET @FromDate = ISNULL(@FromDate, '2000-01-01');
    SET @ToDate = ISNULL(@ToDate, '2100-12-31');

    -- Step 1: invoiced amount (without tax) per site
    WITH Invoiced AS (
        SELECT SiteId, SUM(Amount) AS Total
        FROM dbo.Invoices
        WHERE InvoiceDate BETWEEN @FromDate AND @ToDate
        GROUP BY SiteId
    ),
    -- Step 2: labour cost per site (value of each attendance day)
    Labour AS (
        SELECT SiteId, SUM(dbo.fnDayWage(Status, DailyWage, OvertimeHours)) AS Total
        FROM dbo.Attendance
        WHERE AttendanceDate BETWEEN @FromDate AND @ToDate
        GROUP BY SiteId
    ),
    -- Step 3: site expenses per site (material, transport... not vehicle bills)
    SiteExpenses AS (
        SELECT SiteId, SUM(Amount) AS Total
        FROM dbo.Expenses
        WHERE VehicleId IS NULL AND ExpenseDate BETWEEN @FromDate AND @ToDate
        GROUP BY SiteId
    ),
    -- Step 4: machine cost per site (our vehicles that worked there)
    Machines AS (
        SELECT SiteId, SUM(Amount) AS Total
        FROM dbo.VehicleUsage
        WHERE UsageDate BETWEEN @FromDate AND @ToDate
        GROUP BY SiteId
    )
    -- Step 5: put it together for every site
    SELECT s.SiteId,
           s.SiteName,
           c.ClientName,
           ISNULL(i.Total, 0) AS Invoiced,
           ISNULL(l.Total, 0) AS Labour,
           ISNULL(e.Total, 0) AS SiteExpenses,
           ISNULL(m.Total, 0) AS MachineCost,
           ISNULL(i.Total, 0) - ISNULL(l.Total, 0) - ISNULL(e.Total, 0) - ISNULL(m.Total, 0) AS Profit
    FROM dbo.Sites s
    JOIN dbo.Clients c ON c.ClientId = s.ClientId
    LEFT JOIN Invoiced i ON i.SiteId = s.SiteId
    LEFT JOIN Labour l ON l.SiteId = s.SiteId
    LEFT JOIN SiteExpenses e ON e.SiteId = s.SiteId
    LEFT JOIN Machines m ON m.SiteId = s.SiteId
    ORDER BY s.SiteName;
END
