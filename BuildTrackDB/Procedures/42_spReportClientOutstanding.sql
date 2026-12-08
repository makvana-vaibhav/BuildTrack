-- Billed, received and pending amount for every client, highest pending first.
CREATE OR ALTER PROCEDURE dbo.spReportClientOutstanding
AS
BEGIN
    SET NOCOUNT ON;
    SELECT x.ClientId, x.ClientName, x.PhoneNumber, x.Billed, x.Received, x.Billed - x.Received AS Pending
    FROM (
        SELECT c.ClientId, c.ClientName, c.PhoneNumber,
            (SELECT ISNULL(SUM(i.TotalAmount), 0) FROM dbo.Invoices i
              JOIN dbo.Sites s ON s.SiteId = i.SiteId WHERE s.ClientId = c.ClientId) AS Billed,
            (SELECT ISNULL(SUM(cp.Amount), 0) FROM dbo.ClientPayments cp
              JOIN dbo.Invoices i ON i.InvoiceId = cp.InvoiceId
              JOIN dbo.Sites s ON s.SiteId = i.SiteId WHERE s.ClientId = c.ClientId) AS Received
        FROM dbo.Clients c
    ) x
    ORDER BY Pending DESC, x.ClientName;
END
