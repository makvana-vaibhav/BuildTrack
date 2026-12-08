-- Wage calculation for a date range (also the data for the wage slip).
--   Earned  = sum of day values from attendance (see dbo.fnDayWage)
--   Pending = Earned - Advances - SalaryPaid
-- Pass @WorkerId for one worker's slip, or leave it NULL for everyone with activity in the range.
-- @SiteId limits the earned amount to attendance marked at that site.
CREATE OR ALTER PROCEDURE dbo.spWageSummaryGet
    @FromDate DATE,
    @ToDate DATE,
    @WorkerId INT = NULL,
    @SiteId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    WITH E AS (
        SELECT WorkerId,
               SUM(CASE WHEN Status = 'Present'  THEN 1 ELSE 0 END) AS PresentDays,
               SUM(CASE WHEN Status = 'Half Day' THEN 1 ELSE 0 END) AS HalfDays,
               SUM(CASE WHEN Status = 'Overtime' THEN 1 ELSE 0 END) AS OvertimeDays,
               SUM(CASE WHEN Status = 'Absent'   THEN 1 ELSE 0 END) AS AbsentDays,
               SUM(OvertimeHours) AS OvertimeHours,
               SUM(dbo.fnDayWage(Status, DailyWage, OvertimeHours)) AS Earned
        FROM dbo.Attendance
        WHERE AttendanceDate BETWEEN @FromDate AND @ToDate
          AND (@SiteId IS NULL OR SiteId = @SiteId)
        GROUP BY WorkerId
    ),
    P AS (
        SELECT WorkerId,
               SUM(CASE WHEN PaymentType = 'Advance' THEN Amount ELSE 0 END) AS Advances,
               SUM(CASE WHEN PaymentType = 'Salary'  THEN Amount ELSE 0 END) AS SalaryPaid
        FROM dbo.Salary
        WHERE PaymentDate BETWEEN @FromDate AND @ToDate
        GROUP BY WorkerId
    )
    SELECT w.WorkerId, w.FullName, w.Skill, w.DailyWage,
           ISNULL(E.PresentDays, 0) AS PresentDays, ISNULL(E.HalfDays, 0) AS HalfDays,
           ISNULL(E.OvertimeDays, 0) AS OvertimeDays, ISNULL(E.AbsentDays, 0) AS AbsentDays,
           ISNULL(E.OvertimeHours, 0) AS OvertimeHours,
           ISNULL(E.Earned, 0) AS Earned,
           ISNULL(P.Advances, 0) AS Advances,
           ISNULL(P.SalaryPaid, 0) AS SalaryPaid,
           ISNULL(E.Earned, 0) - ISNULL(P.Advances, 0) - ISNULL(P.SalaryPaid, 0) AS Pending
    FROM dbo.Workers w
    LEFT JOIN E ON E.WorkerId = w.WorkerId
    LEFT JOIN P ON P.WorkerId = w.WorkerId
    WHERE (@WorkerId IS NULL OR w.WorkerId = @WorkerId)
      AND (@WorkerId IS NOT NULL OR E.WorkerId IS NOT NULL OR P.WorkerId IS NOT NULL)
    ORDER BY w.FullName;
END
