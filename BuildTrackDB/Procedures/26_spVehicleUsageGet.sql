CREATE OR ALTER PROCEDURE dbo.spVehicleUsageGet
    @VehicleId INT = NULL,
    @SiteId INT = NULL,
    @DriverUserId INT = NULL,
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UsageId, u.VehicleId, v.VehicleNumber, u.UsageDate, u.DriverUserId, d.FullName AS DriverName,
           u.SiteId, s.SiteName, u.RentedTo, u.Quantity, u.Rate, u.Amount,
           u.StartReading, u.EndReading, u.Notes, u.CreatedAt
    FROM dbo.VehicleUsage u
    JOIN dbo.Vehicles v ON v.VehicleId = u.VehicleId
    LEFT JOIN dbo.Users d ON d.UserId = u.DriverUserId
    LEFT JOIN dbo.Sites s ON s.SiteId = u.SiteId
    WHERE (@VehicleId IS NULL OR u.VehicleId = @VehicleId)
      AND (@SiteId IS NULL OR u.SiteId = @SiteId)
      AND (@DriverUserId IS NULL OR u.DriverUserId = @DriverUserId)
      AND (@FromDate IS NULL OR u.UsageDate >= @FromDate)
      AND (@ToDate IS NULL OR u.UsageDate <= @ToDate)
    ORDER BY u.UsageDate DESC, u.UsageId DESC;
END
