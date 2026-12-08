-- Paid, Pending and Status are calculated from ClientPayments (nothing is stored):
--   Status = 'Paid' when nothing is pending, 'Partial' when something is paid, otherwise 'Unpaid'.
CREATE OR ALTER PROCEDURE dbo.spInvoicesGet
    @InvoiceId INT = NULL,
    @SiteId INT = NULL,
    @ClientId INT = NULL,
    @Status NVARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM (
        SELECT i.InvoiceId, i.InvoiceNumber, i.SiteId, s.SiteName, s.ClientId, c.ClientName,
               i.InvoiceDate, i.DueDate, i.Description, i.Amount, i.TaxPercent, i.TotalAmount,
               p.Paid, i.TotalAmount - p.Paid AS Pending,
               CASE WHEN i.TotalAmount - p.Paid <= 0 THEN 'Paid'
                    WHEN p.Paid > 0 THEN 'Partial'
                    ELSE 'Unpaid' END AS Status,
               i.CreatedAt
        FROM dbo.Invoices i
        JOIN dbo.Sites s ON s.SiteId = i.SiteId
        JOIN dbo.Clients c ON c.ClientId = s.ClientId
        CROSS APPLY (SELECT ISNULL(SUM(cp.Amount), 0) AS Paid FROM dbo.ClientPayments cp WHERE cp.InvoiceId = i.InvoiceId) p
        WHERE (@InvoiceId IS NULL OR i.InvoiceId = @InvoiceId)
          AND (@SiteId IS NULL OR i.SiteId = @SiteId)
          AND (@ClientId IS NULL OR s.ClientId = @ClientId)
    ) x
    WHERE (@Status IS NULL OR x.Status = @Status)
    ORDER BY x.InvoiceDate DESC, x.InvoiceId DESC;
END
