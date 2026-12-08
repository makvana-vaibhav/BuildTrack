-- Owner: no filters. Driver: pass @DriverUserId to see only their own vehicle.
-- NextServiceAt is the reading at which the next service is due.
CREATE OR ALTER PROCEDURE dbo.spVehiclesGet
    @VehicleId INT = NULL,
    @SiteId INT = NULL,
    @DriverUserId INT = NULL,
    @IsActive BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT v.VehicleId, v.VehicleTypeId, t.TypeName, t.BillingUnit, v.VehicleNumber, v.ModelName,
           v.DriverUserId, d.FullName AS DriverName, v.SiteId, s.SiteName, v.Rate, v.CurrentReading,
           v.ServiceInterval, v.LastServiceReading, v.LastServiceReading + v.ServiceInterval AS NextServiceAt,
           v.ExpectedFuelAverage, v.InsuranceExpiry, v.PUCExpiry, v.FitnessExpiry, v.PermitExpiry,
           v.IsActive, v.CreatedAt, v.UpdatedAt
    FROM dbo.Vehicles v
    JOIN dbo.VehicleTypeMaster t ON t.VehicleTypeId = v.VehicleTypeId
    LEFT JOIN dbo.Users d ON d.UserId = v.DriverUserId
    LEFT JOIN dbo.Sites s ON s.SiteId = v.SiteId
    WHERE (@VehicleId IS NULL OR v.VehicleId = @VehicleId)
      AND (@SiteId IS NULL OR v.SiteId = @SiteId)
      AND (@DriverUserId IS NULL OR v.DriverUserId = @DriverUserId)
      AND (@IsActive IS NULL OR v.IsActive = @IsActive)
    ORDER BY v.VehicleNumber;
END
