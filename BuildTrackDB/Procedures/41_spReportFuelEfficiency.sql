-- Report: fuel efficiency of every vehicle for one month.
--   Litres = diesel filled (from Expenses)
--   Units  = km or hours run (EndReading - StartReading from VehicleUsage)
--   Truck   (Trip): Average = km per litre   -> lower than expected is bad
--   Machine (Hour): Average = litres per hour -> higher than expected is bad
-- IsUnusual = 1 when the average is more than 20% worse than expected.
CREATE OR ALTER PROCEDURE dbo.spReportFuelEfficiency
    @Year INT,
    @Month INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Step 1: diesel litres per vehicle in the month
    WITH Fuel AS (
        SELECT VehicleId, SUM(FuelLitres) AS Litres
        FROM dbo.Expenses
        WHERE FuelLitres > 0
          AND YEAR(ExpenseDate) = @Year AND MONTH(ExpenseDate) = @Month
        GROUP BY VehicleId
    ),
    -- Step 2: km / hours run per vehicle in the month
    Run AS (
        SELECT VehicleId, SUM(EndReading - StartReading) AS Units
        FROM dbo.VehicleUsage
        WHERE StartReading IS NOT NULL AND EndReading IS NOT NULL
          AND YEAR(UsageDate) = @Year AND MONTH(UsageDate) = @Month
        GROUP BY VehicleId
    ),
    -- Step 3: work out the average (NULLIF avoids divide by zero)
    Result AS (
        SELECT v.VehicleId, v.VehicleNumber, t.TypeName, t.BillingUnit, v.ExpectedFuelAverage,
               f.Litres,
               ISNULL(r.Units, 0) AS Units,
               CASE WHEN t.BillingUnit = 'Trip'
                    THEN r.Units / NULLIF(f.Litres, 0)   -- km per litre
                    ELSE f.Litres / NULLIF(r.Units, 0)   -- litres per hour
               END AS AverageValue
        FROM dbo.Vehicles v
        JOIN dbo.VehicleTypeMaster t ON t.VehicleTypeId = v.VehicleTypeId
        JOIN Fuel f ON f.VehicleId = v.VehicleId          -- only vehicles that took diesel
        LEFT JOIN Run r ON r.VehicleId = v.VehicleId
    )
    -- Step 4: compare with the expected average
    SELECT *,
           CASE WHEN BillingUnit = 'Trip' AND AverageValue < ExpectedFuelAverage * 0.8 THEN 1
                WHEN BillingUnit = 'Hour' AND AverageValue > ExpectedFuelAverage * 1.2 THEN 1
                ELSE 0 END AS IsUnusual
    FROM Result
    ORDER BY VehicleNumber;
END
