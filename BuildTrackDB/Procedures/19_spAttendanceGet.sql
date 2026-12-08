-- Two uses:
-- 1) Daily screen: pass @SiteId + @AttendanceDate. Returns every active worker of that site
--    with their status for the date (Status is NULL if not marked yet).
-- 2) History: pass @WorkerId and/or @SiteId with @FromDate / @ToDate. Returns the saved rows.
CREATE OR ALTER PROCEDURE dbo.spAttendanceGet
    @SiteId INT = NULL,
    @AttendanceDate DATE = NULL,
    @WorkerId INT = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @SiteId IS NOT NULL AND @AttendanceDate IS NOT NULL
    BEGIN
        SELECT w.WorkerId, w.FullName, w.Skill, w.DailyWage,
               a.AttendanceId, a.Status, ISNULL(a.OvertimeHours, 0) AS OvertimeHours
        FROM dbo.Workers w
        LEFT JOIN dbo.Attendance a ON a.WorkerId = w.WorkerId AND a.AttendanceDate = @AttendanceDate
        WHERE w.SiteId = @SiteId AND w.IsActive = 1
        ORDER BY w.FullName;
    END
    ELSE
    BEGIN
        SELECT a.AttendanceId, a.WorkerId, w.FullName, a.SiteId, s.SiteName, a.AttendanceDate,
               a.Status, a.OvertimeHours, a.DailyWage,
               dbo.fnDayWage(a.Status, a.DailyWage, a.OvertimeHours) AS DayValue
        FROM dbo.Attendance a
        JOIN dbo.Workers w ON w.WorkerId = a.WorkerId
        JOIN dbo.Sites s ON s.SiteId = a.SiteId
        WHERE (@WorkerId IS NULL OR a.WorkerId = @WorkerId)
          AND (@SiteId IS NULL OR a.SiteId = @SiteId)
          AND (@FromDate IS NULL OR a.AttendanceDate >= @FromDate)
          AND (@ToDate IS NULL OR a.AttendanceDate <= @ToDate)
        ORDER BY a.AttendanceDate DESC, w.FullName;
    END
END
