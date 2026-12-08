-- Report: how much each client has been billed, has paid, and still owes.
-- Pending = Billed - Received (highest pending first)
CREATE OR ALTER PROCEDURE dbo.spReportClientOutstanding
AS
BEGIN
    SET NOCOUNT ON;

    -- Step 1: total billed per client (invoice -> site -> client)
    WITH Billed AS (
        SELECT s.ClientId, SUM(i.TotalAmount) AS Total
        FROM dbo.Invoices i
        JOIN dbo.Sites s ON s.SiteId = i.SiteId
        GROUP BY s.ClientId
    ),
    -- Step 2: total received per client (payment -> invoice -> site -> client)
    Received AS (
        SELECT s.ClientId, SUM(p.Amount) AS Total
        FROM dbo.ClientPayments p
        JOIN dbo.Invoices i ON i.InvoiceId = p.InvoiceId
        JOIN dbo.Sites s ON s.SiteId = i.SiteId
        GROUP BY s.ClientId
    )
    -- Step 3: put it together for every client
    SELECT c.ClientId,
           c.ClientName,
           c.PhoneNumber,
           ISNULL(b.Total, 0) AS Billed,
           ISNULL(r.Total, 0) AS Received,
           ISNULL(b.Total, 0) - ISNULL(r.Total, 0) AS Pending
    FROM dbo.Clients c
    LEFT JOIN Billed b ON b.ClientId = c.ClientId
    LEFT JOIN Received r ON r.ClientId = c.ClientId
    ORDER BY Pending DESC, c.ClientName;
END
