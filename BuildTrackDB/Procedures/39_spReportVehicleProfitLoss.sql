-- Report: profit or loss of every vehicle.
-- Profit = Income - (Expenses + Maintenance)
-- Dates are optional. NULL = all time.
CREATE OR ALTER PROCEDURE dbo.spReportVehicleProfitLoss
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- No dates given = take everything
    SET @FromDate = ISNULL(@FromDate, '2000-01-01');
    SET @ToDate = ISNULL(@ToDate, '2100-12-31');

    -- Step 1: income per vehicle (trips / hours x rate, own sites + rented out)
    WITH Income AS (
        SELECT VehicleId, SUM(Amount) AS Total
        FROM dbo.VehicleUsage
        WHERE UsageDate BETWEEN @FromDate AND @ToDate
        GROUP BY VehicleId
    ),
    -- Step 2: expenses per vehicle (diesel, repair, parts, tyres)
    VehicleExpenses AS (
        SELECT VehicleId, SUM(Amount) AS Total
        FROM dbo.Expenses
        WHERE VehicleId IS NOT NULL AND ExpenseDate BETWEEN @FromDate AND @ToDate
        GROUP BY VehicleId
    ),
    -- Step 3: service cost per vehicle
    Maintenance AS (
        SELECT VehicleId, SUM(Cost) AS Total
        FROM dbo.MaintenanceRecords
        WHERE ServiceDate BETWEEN @FromDate AND @ToDate
        GROUP BY VehicleId
    )
    -- Step 4: put it together for every vehicle
    SELECT v.VehicleId,
           v.VehicleNumber,
           t.TypeName,
           ISNULL(i.Total, 0) AS Income,
           ISNULL(e.Total, 0) AS Expenses,
           ISNULL(m.Total, 0) AS Maintenance,
           ISNULL(i.Total, 0) - ISNULL(e.Total, 0) - ISNULL(m.Total, 0) AS Profit
    FROM dbo.Vehicles v
    JOIN dbo.VehicleTypeMaster t ON t.VehicleTypeId = v.VehicleTypeId
    LEFT JOIN Income i ON i.VehicleId = v.VehicleId
    LEFT JOIN VehicleExpenses e ON e.VehicleId = v.VehicleId
    LEFT JOIN Maintenance m ON m.VehicleId = v.VehicleId
    ORDER BY v.VehicleNumber;
END
