-- INSERT is "save": if the worker already has a row for that date it is updated instead,
-- so the supervisor can press Save again on the same day without creating duplicates.
-- The worker's current DailyWage is copied into the row when it is first created.
CREATE OR ALTER PROCEDURE dbo.spAttendanceManage
    @Action NVARCHAR(10),
    @AttendanceId INT = NULL,
    @WorkerId INT = NULL,
    @SiteId INT = NULL,
    @AttendanceDate DATE = NULL,
    @Status NVARCHAR(10) = NULL,
    @OvertimeHours DECIMAL(4,1) = 0,
    @MarkedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Attendance WHERE WorkerId = @WorkerId AND AttendanceDate = @AttendanceDate)
            BEGIN
                UPDATE dbo.Attendance
                SET SiteId = @SiteId, Status = @Status, OvertimeHours = @OvertimeHours,
                    MarkedByUserId = @MarkedByUserId, UpdatedAt = SYSUTCDATETIME()
                WHERE WorkerId = @WorkerId AND AttendanceDate = @AttendanceDate;
                SELECT 1 AS Success, 'Updated.' AS Message, NULL AS AttendanceId;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.Attendance (WorkerId, SiteId, AttendanceDate, Status, OvertimeHours, DailyWage, MarkedByUserId)
                SELECT @WorkerId, @SiteId, @AttendanceDate, @Status, @OvertimeHours, w.DailyWage, @MarkedByUserId
                FROM dbo.Workers w WHERE w.WorkerId = @WorkerId;
                SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS AttendanceId;
            END
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Attendance
            SET Status = @Status, OvertimeHours = @OvertimeHours, MarkedByUserId = @MarkedByUserId, UpdatedAt = SYSUTCDATETIME()
            WHERE AttendanceId = @AttendanceId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS AttendanceId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Attendance WHERE AttendanceId = @AttendanceId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS AttendanceId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS AttendanceId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS AttendanceId;
    END CATCH
END
