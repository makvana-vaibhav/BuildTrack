-- Profit & loss of each vehicle.
--   Income      = usage amounts (own sites and rented out)
--   Expenses    = diesel, repairs, parts, tyres... entered against the vehicle
--   Maintenance = service costs
--   Profit      = Income - (Expenses + Maintenance)
-- Leave the dates NULL for all time.
CREATE OR ALTER PROCEDURE dbo.spReportVehicleProfitLoss
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT x.VehicleId, x.VehicleNumber, x.TypeName, x.Income, x.Expenses, x.Maintenance,
           x.Income - (x.Expenses + x.Maintenance) AS Profit
    FROM (
        SELECT v.VehicleId, v.VehicleNumber, t.TypeName,
            (SELECT ISNULL(SUM(u.Amount), 0) FROM dbo.VehicleUsage u
              WHERE u.VehicleId = v.VehicleId AND (@FromDate IS NULL OR u.UsageDate >= @FromDate)
                AND (@ToDate IS NULL OR u.UsageDate <= @ToDate)) AS Income,
            (SELECT ISNULL(SUM(e.Amount), 0) FROM dbo.Expenses e
              WHERE e.VehicleId = v.VehicleId AND (@FromDate IS NULL OR e.ExpenseDate >= @FromDate)
                AND (@ToDate IS NULL OR e.ExpenseDate <= @ToDate)) AS Expenses,
            (SELECT ISNULL(SUM(m.Cost), 0) FROM dbo.MaintenanceRecords m
              WHERE m.VehicleId = v.VehicleId AND (@FromDate IS NULL OR m.ServiceDate >= @FromDate)
                AND (@ToDate IS NULL OR m.ServiceDate <= @ToDate)) AS Maintenance
        FROM dbo.Vehicles v
        JOIN dbo.VehicleTypeMaster t ON t.VehicleTypeId = v.VehicleTypeId
    ) x
    ORDER BY x.VehicleNumber;
END
