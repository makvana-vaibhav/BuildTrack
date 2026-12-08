-- On INSERT the vehicle's LastServiceReading is set to ReadingAtService,
-- which restarts the "service due" count (see spAlertsGet).
CREATE OR ALTER PROCEDURE dbo.spMaintenanceRecordsManage
    @Action NVARCHAR(10),
    @MaintenanceId INT = NULL,
    @VehicleId INT = NULL,
    @ServiceDate DATE = NULL,
    @ReadingAtService DECIMAL(10,2) = NULL,
    @WorkDone NVARCHAR(500) = NULL,
    @Cost DECIMAL(12,2) = NULL,
    @GarageName NVARCHAR(150) = NULL,
    @BillPhotoPath NVARCHAR(255) = NULL,
    @AddedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.MaintenanceRecords (VehicleId, ServiceDate, ReadingAtService, WorkDone, Cost, GarageName, BillPhotoPath, AddedByUserId)
            VALUES (@VehicleId, @ServiceDate, @ReadingAtService, @WorkDone, @Cost, @GarageName, @BillPhotoPath, @AddedByUserId);
            DECLARE @NewId INT = CAST(SCOPE_IDENTITY() AS INT);

            UPDATE dbo.Vehicles
            SET LastServiceReading = @ReadingAtService,
                CurrentReading = CASE WHEN CurrentReading < @ReadingAtService THEN @ReadingAtService ELSE CurrentReading END,
                UpdatedAt = SYSUTCDATETIME()
            WHERE VehicleId = @VehicleId AND LastServiceReading < @ReadingAtService;

            SELECT 1 AS Success, 'Created.' AS Message, @NewId AS MaintenanceId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.MaintenanceRecords
            SET ServiceDate = @ServiceDate, ReadingAtService = @ReadingAtService, WorkDone = @WorkDone,
                Cost = @Cost, GarageName = @GarageName, BillPhotoPath = @BillPhotoPath
            WHERE MaintenanceId = @MaintenanceId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS MaintenanceId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.MaintenanceRecords WHERE MaintenanceId = @MaintenanceId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS MaintenanceId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS MaintenanceId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS MaintenanceId;
    END CATCH
END
