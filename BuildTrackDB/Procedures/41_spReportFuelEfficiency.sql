-- Fuel efficiency of each vehicle for one month.
--   Litres = diesel litres entered in Expenses
--   Units  = km or engine hours run (EndReading - StartReading in VehicleUsage)
--   Trucks (Trip)    : AverageValue = km per litre   (higher is better)
--   Machines (Hour)  : AverageValue = litres per hour (lower is better)
-- IsUnusual = more than 20% worse than the vehicle's ExpectedFuelAverage.
CREATE OR ALTER PROCEDURE dbo.spReportFuelEfficiency
    @Year INT,
    @Month INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MonthStart DATE = DATEFROMPARTS(@Year, @Month, 1);
    DECLARE @MonthEnd DATE = EOMONTH(@MonthStart);

    SELECT x.VehicleId, x.VehicleNumber, x.TypeName, x.BillingUnit, x.Litres, x.Units, x.AverageValue,
           x.ExpectedFuelAverage,
           CASE WHEN x.ExpectedFuelAverage IS NULL OR x.AverageValue IS NULL THEN 0
                WHEN x.BillingUnit = 'Trip' AND x.AverageValue < x.ExpectedFuelAverage * 0.8 THEN 1
                WHEN x.BillingUnit = 'Hour' AND x.AverageValue > x.ExpectedFuelAverage * 1.2 THEN 1
                ELSE 0 END AS IsUnusual
    FROM (
        SELECT v.VehicleId, v.VehicleNumber, t.TypeName, t.BillingUnit, v.ExpectedFuelAverage,
               f.Litres, ISNULL(u.Units, 0) AS Units,
               CASE WHEN f.Litres > 0 AND u.Units > 0
                    THEN CASE WHEN t.BillingUnit = 'Trip' THEN u.Units / f.Litres ELSE f.Litres / u.Units END
                    END AS AverageValue
        FROM dbo.Vehicles v
        JOIN dbo.VehicleTypeMaster t ON t.VehicleTypeId = v.VehicleTypeId
        CROSS APPLY (SELECT ISNULL(SUM(e.FuelLitres), 0) AS Litres FROM dbo.Expenses e
                     WHERE e.VehicleId = v.VehicleId AND e.FuelLitres IS NOT NULL
                       AND e.ExpenseDate BETWEEN @MonthStart AND @MonthEnd) f
        CROSS APPLY (SELECT SUM(us.EndReading - us.StartReading) AS Units FROM dbo.VehicleUsage us
                     WHERE us.VehicleId = v.VehicleId AND us.StartReading IS NOT NULL AND us.EndReading IS NOT NULL
                       AND us.UsageDate BETWEEN @MonthStart AND @MonthEnd) u
        WHERE f.Litres > 0
    ) x
    ORDER BY x.VehicleNumber;
END
