-- Full service / repair history of a vehicle, newest first.
CREATE OR ALTER PROCEDURE dbo.spMaintenanceRecordsGet
    @VehicleId INT = NULL,
    @MaintenanceId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.MaintenanceId, m.VehicleId, v.VehicleNumber, m.ServiceDate, m.ReadingAtService, m.WorkDone,
           m.Cost, m.GarageName, m.BillPhotoPath, m.AddedByUserId, m.CreatedAt
    FROM dbo.MaintenanceRecords m
    JOIN dbo.Vehicles v ON v.VehicleId = m.VehicleId
    WHERE (@VehicleId IS NULL OR m.VehicleId = @VehicleId)
      AND (@MaintenanceId IS NULL OR m.MaintenanceId = @MaintenanceId)
    ORDER BY m.ServiceDate DESC, m.MaintenanceId DESC;
END
