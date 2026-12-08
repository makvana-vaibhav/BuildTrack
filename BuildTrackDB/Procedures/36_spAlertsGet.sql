-- Alerts are worked out from the data when this is called (no background job).
--   DocumentExpiry : Insurance / PUC / Fitness / Permit expires within @ExpiryDays days (or already expired)
--   ServiceDue     : vehicle used 90% or more of its service interval since the last service
--   IdleMachine    : active vehicle assigned to a site with no usage in the last @IdleDays days
--   UnusualDiesel  : this month's fuel average is more than 20% worse than the vehicle's expected average
--                    (trucks: km per litre is lower, machines: litres per hour is higher)
--   OverdueInvoice : past due date with an amount still pending
CREATE OR ALTER PROCEDURE dbo.spAlertsGet
    @ExpiryDays INT = 15,
    @IdleDays INT = 3
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @MonthStart DATE = DATEFROMPARTS(YEAR(@Today), MONTH(@Today), 1);

    -- Document expiry
    SELECT 'DocumentExpiry' AS AlertType,
           v.VehicleNumber + ' - ' + d.DocName +
               CASE WHEN d.ExpiryDate < @Today THEN ' expired on ' ELSE ' expires on ' END +
               CONVERT(NVARCHAR(10), d.ExpiryDate, 105) AS Message,
           v.VehicleId, CAST(NULL AS INT) AS InvoiceId, d.ExpiryDate AS AlertDate
    FROM dbo.Vehicles v
    CROSS APPLY (VALUES ('Insurance', v.InsuranceExpiry), ('PUC', v.PUCExpiry),
                        ('Fitness', v.FitnessExpiry), ('Permit', v.PermitExpiry)) d(DocName, ExpiryDate)
    WHERE v.IsActive = 1 AND d.ExpiryDate IS NOT NULL AND d.ExpiryDate <= DATEADD(DAY, @ExpiryDays, @Today)

    UNION ALL

    -- Service due
    SELECT 'ServiceDue',
           v.VehicleNumber + ' - service due at ' + CAST(v.LastServiceReading + v.ServiceInterval AS NVARCHAR(20)) +
               ' (current ' + CAST(v.CurrentReading AS NVARCHAR(20)) + ')',
           v.VehicleId, NULL, NULL
    FROM dbo.Vehicles v
    WHERE v.IsActive = 1 AND v.ServiceInterval IS NOT NULL
      AND v.CurrentReading >= v.LastServiceReading + (v.ServiceInterval * 0.9)

    UNION ALL

    -- Idle machine
    SELECT 'IdleMachine',
           v.VehicleNumber + ' has not been used in the last ' + CAST(@IdleDays AS NVARCHAR(10)) + ' days',
           v.VehicleId, NULL, NULL
    FROM dbo.Vehicles v
    WHERE v.IsActive = 1 AND v.SiteId IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM dbo.VehicleUsage u
                      WHERE u.VehicleId = v.VehicleId AND u.UsageDate >= DATEADD(DAY, -@IdleDays, @Today))

    UNION ALL

    -- Unusual diesel use (this month)
    SELECT 'UnusualDiesel',
           x.VehicleNumber + ' - fuel average ' + CAST(CAST(x.AvgValue AS DECIMAL(10,2)) AS NVARCHAR(20)) +
               ' against expected ' + CAST(x.ExpectedFuelAverage AS NVARCHAR(20)),
           x.VehicleId, NULL, NULL
    FROM (
        SELECT v.VehicleId, v.VehicleNumber, v.ExpectedFuelAverage, t.BillingUnit,
               CASE WHEN t.BillingUnit = 'Trip' THEN u.Units / fu.Litres ELSE fu.Litres / u.Units END AS AvgValue
        FROM dbo.Vehicles v
        JOIN dbo.VehicleTypeMaster t ON t.VehicleTypeId = v.VehicleTypeId
        CROSS APPLY (SELECT SUM(e.FuelLitres) AS Litres
                     FROM dbo.Expenses e
                     WHERE e.VehicleId = v.VehicleId AND e.FuelLitres IS NOT NULL AND e.ExpenseDate >= @MonthStart) fu
        CROSS APPLY (SELECT SUM(us.EndReading - us.StartReading) AS Units
                     FROM dbo.VehicleUsage us
                     WHERE us.VehicleId = v.VehicleId AND us.UsageDate >= @MonthStart
                       AND us.StartReading IS NOT NULL AND us.EndReading IS NOT NULL) u
        WHERE v.ExpectedFuelAverage IS NOT NULL AND fu.Litres > 0 AND u.Units > 0
    ) x
    WHERE (x.BillingUnit = 'Trip' AND x.AvgValue < x.ExpectedFuelAverage * 0.8)
       OR (x.BillingUnit = 'Hour' AND x.AvgValue > x.ExpectedFuelAverage * 1.2)

    UNION ALL

    -- Overdue client payments
    SELECT 'OverdueInvoice',
           i.InvoiceNumber + ' - ' + c.ClientName + ' owes ' + CAST(i.TotalAmount - p.Paid AS NVARCHAR(20)) +
               ' (due ' + CONVERT(NVARCHAR(10), i.DueDate, 105) + ')',
           NULL, i.InvoiceId, i.DueDate
    FROM dbo.Invoices i
    JOIN dbo.Sites s ON s.SiteId = i.SiteId
    JOIN dbo.Clients c ON c.ClientId = s.ClientId
    CROSS APPLY (SELECT ISNULL(SUM(cp.Amount), 0) AS Paid FROM dbo.ClientPayments cp WHERE cp.InvoiceId = i.InvoiceId) p
    WHERE i.DueDate IS NOT NULL AND i.DueDate < @Today AND i.TotalAmount - p.Paid > 0

    ORDER BY AlertType, AlertDate;
END
