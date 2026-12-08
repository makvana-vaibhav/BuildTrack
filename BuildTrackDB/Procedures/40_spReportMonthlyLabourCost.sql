-- Labour cost of one month, per worker per site.
-- DaysWorked counts Present and Overtime as 1 and Half Day as 0.5.
CREATE OR ALTER PROCEDURE dbo.spReportMonthlyLabourCost
    @Year INT,
    @Month INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT w.WorkerId, w.FullName, a.SiteId, s.SiteName,
           SUM(CASE a.Status WHEN 'Present' THEN 1.0 WHEN 'Overtime' THEN 1.0 WHEN 'Half Day' THEN 0.5 ELSE 0 END) AS DaysWorked,
           SUM(a.OvertimeHours) AS OvertimeHours,
           SUM(dbo.fnDayWage(a.Status, a.DailyWage, a.OvertimeHours)) AS LabourCost
    FROM dbo.Attendance a
    JOIN dbo.Workers w ON w.WorkerId = a.WorkerId
    JOIN dbo.Sites s ON s.SiteId = a.SiteId
    WHERE YEAR(a.AttendanceDate) = @Year AND MONTH(a.AttendanceDate) = @Month
    GROUP BY w.WorkerId, w.FullName, a.SiteId, s.SiteName
    ORDER BY s.SiteName, w.FullName;
END
