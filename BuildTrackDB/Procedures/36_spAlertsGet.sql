-- Alerts for the owner's dashboard. Worked out from the data each time this is called
-- (no background job). Each step below adds one type of alert to the @Alerts list.
--   1. DocumentExpiry : Insurance / PUC / Fitness / Permit expires within @ExpiryDays days (or expired)
--   2. ServiceDue     : 90% or more of the service interval used since the last service
--   3. IdleMachine    : vehicle is on a site but has no usage entry for @IdleDays days
--   4. UnusualDiesel  : this month's fuel average is more than 20% worse than expected
--   5. OverdueInvoice : invoice is past its due date and money is still pending
CREATE OR ALTER PROCEDURE dbo.spAlertsGet
    @ExpiryDays INT = 15,
    @IdleDays INT = 3
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Today DATE = CAST(GETDATE() AS DATE);

    -- The list we fill and return at the end
    DECLARE @Alerts TABLE (
        AlertType NVARCHAR(20),
        Message NVARCHAR(300),
        VehicleId INT NULL,
        InvoiceId INT NULL,
        AlertDate DATE NULL
    );

    -- 1. Document expiry
    --    First turn each vehicle's 4 expiry dates into 4 rows, then keep the ones expiring soon.
    INSERT INTO @Alerts (AlertType, Message, VehicleId, AlertDate)
    SELECT 'DocumentExpiry',
           d.VehicleNumber + ' - ' + d.DocName
               + CASE WHEN d.ExpiryDate < @Today THEN ' expired on ' ELSE ' expires on ' END
               + CONVERT(NVARCHAR(10), d.ExpiryDate, 105),
           d.VehicleId,
           d.ExpiryDate
    FROM (
        SELECT VehicleId, VehicleNumber, 'Insurance' AS DocName, InsuranceExpiry AS ExpiryDate FROM dbo.Vehicles WHERE IsActive = 1
        UNION ALL
        SELECT VehicleId, VehicleNumber, 'PUC', PUCExpiry FROM dbo.Vehicles WHERE IsActive = 1
        UNION ALL
        SELECT VehicleId, VehicleNumber, 'Fitness', FitnessExpiry FROM dbo.Vehicles WHERE IsActive = 1
        UNION ALL
        SELECT VehicleId, VehicleNumber, 'Permit', PermitExpiry FROM dbo.Vehicles WHERE IsActive = 1
    ) d
    WHERE d.ExpiryDate <= DATEADD(DAY, @ExpiryDays, @Today);   -- empty dates are skipped automatically

    -- 2. Service due
    --    Next service is at LastServiceReading + ServiceInterval. Alert when 90% of it is used.
    INSERT INTO @Alerts (AlertType, Message, VehicleId)
    SELECT 'ServiceDue',
           VehicleNumber + ' - service due at ' + CAST(LastServiceReading + ServiceInterval AS NVARCHAR(20))
               + ' (current ' + CAST(CurrentReading AS NVARCHAR(20)) + ')',
           VehicleId
    FROM dbo.Vehicles
    WHERE IsActive = 1
      AND ServiceInterval IS NOT NULL
      AND CurrentReading >= LastServiceReading + (ServiceInterval * 0.9);

    -- 3. Idle machine
    --    Vehicle is assigned to a site, but nothing was logged in the last @IdleDays days.
    INSERT INTO @Alerts (AlertType, Message, VehicleId)
    SELECT 'IdleMachine',
           v.VehicleNumber + ' has not been used in the last ' + CAST(@IdleDays AS NVARCHAR(10)) + ' days',
           v.VehicleId
    FROM dbo.Vehicles v
    WHERE v.IsActive = 1
      AND v.SiteId IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM dbo.VehicleUsage u
          WHERE u.VehicleId = v.VehicleId
            AND u.UsageDate >= DATEADD(DAY, -@IdleDays, @Today)
      );

    -- 4. Unusual diesel
    --    Re-use the fuel efficiency report (41) for this month and keep the rows marked unusual,
    --    so the alert and the report always agree. The columns below must match that report.
    DECLARE @Fuel TABLE (
        VehicleId INT, VehicleNumber NVARCHAR(20), TypeName NVARCHAR(50), BillingUnit NVARCHAR(10),
        ExpectedFuelAverage DECIMAL(6,2), Litres DECIMAL(18,2), Units DECIMAL(18,2),
        AverageValue DECIMAL(18,4), IsUnusual INT
    );
    DECLARE @Year INT = YEAR(@Today), @Month INT = MONTH(@Today);
    INSERT INTO @Fuel EXEC dbo.spReportFuelEfficiency @Year, @Month;

    INSERT INTO @Alerts (AlertType, Message, VehicleId)
    SELECT 'UnusualDiesel',
           VehicleNumber + ' - fuel average ' + CAST(CAST(AverageValue AS DECIMAL(10,2)) AS NVARCHAR(20))
               + ' against expected ' + CAST(ExpectedFuelAverage AS NVARCHAR(20)),
           VehicleId
    FROM @Fuel
    WHERE IsUnusual = 1;

    -- 5. Overdue invoice
    --    Paid = sum of payments of that invoice. Pending = Total - Paid.
    INSERT INTO @Alerts (AlertType, Message, InvoiceId, AlertDate)
    SELECT 'OverdueInvoice',
           i.InvoiceNumber + ' - ' + c.ClientName + ' owes ' + CAST(i.TotalAmount - ISNULL(p.Paid, 0) AS NVARCHAR(20))
               + ' (due ' + CONVERT(NVARCHAR(10), i.DueDate, 105) + ')',
           i.InvoiceId,
           i.DueDate
    FROM dbo.Invoices i
    JOIN dbo.Sites s ON s.SiteId = i.SiteId
    JOIN dbo.Clients c ON c.ClientId = s.ClientId
    LEFT JOIN (SELECT InvoiceId, SUM(Amount) AS Paid FROM dbo.ClientPayments GROUP BY InvoiceId) p
           ON p.InvoiceId = i.InvoiceId
    WHERE i.DueDate < @Today
      AND i.TotalAmount - ISNULL(p.Paid, 0) > 0;

    -- Return all alerts
    SELECT AlertType, Message, VehicleId, InvoiceId, AlertDate
    FROM @Alerts
    ORDER BY AlertType, AlertDate;
END
