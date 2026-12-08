CREATE OR ALTER PROCEDURE dbo.spClientPaymentsGet
    @InvoiceId INT = NULL,
    @ClientId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cp.ClientPaymentId, cp.InvoiceId, i.InvoiceNumber, s.ClientId, c.ClientName,
           cp.PaymentDate, cp.Amount, cp.PaymentMode, cp.ReferenceNo, cp.Notes, cp.CreatedAt
    FROM dbo.ClientPayments cp
    JOIN dbo.Invoices i ON i.InvoiceId = cp.InvoiceId
    JOIN dbo.Sites s ON s.SiteId = i.SiteId
    JOIN dbo.Clients c ON c.ClientId = s.ClientId
    WHERE (@InvoiceId IS NULL OR cp.InvoiceId = @InvoiceId)
      AND (@ClientId IS NULL OR s.ClientId = @ClientId)
    ORDER BY cp.PaymentDate DESC, cp.ClientPaymentId DESC;
END
