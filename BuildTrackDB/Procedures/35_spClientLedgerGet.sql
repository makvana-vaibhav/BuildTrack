-- Ledger of one client: invoices are debits, payments are credits, Balance is the running total
-- (what the client still owes after that line).
CREATE OR ALTER PROCEDURE dbo.spClientLedgerGet
    @ClientId INT
AS
BEGIN
    SET NOCOUNT ON;
    WITH Entries AS (
        SELECT i.InvoiceDate AS EntryDate, 1 AS TypeOrder, i.InvoiceId AS RefId, 'Invoice' AS EntryType,
               i.InvoiceNumber AS Reference, i.Description AS Details,
               i.TotalAmount AS Debit, CAST(0 AS DECIMAL(12,2)) AS Credit
        FROM dbo.Invoices i
        JOIN dbo.Sites s ON s.SiteId = i.SiteId
        WHERE s.ClientId = @ClientId

        UNION ALL

        SELECT cp.PaymentDate, 2, cp.ClientPaymentId, 'Payment',
               i.InvoiceNumber, cp.PaymentMode + ISNULL(' - ' + cp.ReferenceNo, ''),
               CAST(0 AS DECIMAL(12,2)), cp.Amount
        FROM dbo.ClientPayments cp
        JOIN dbo.Invoices i ON i.InvoiceId = cp.InvoiceId
        JOIN dbo.Sites s ON s.SiteId = i.SiteId
        WHERE s.ClientId = @ClientId
    )
    SELECT EntryDate, EntryType, Reference, Details, Debit, Credit,
           SUM(Debit - Credit) OVER (ORDER BY EntryDate, TypeOrder, RefId ROWS UNBOUNDED PRECEDING) AS Balance
    FROM Entries
    ORDER BY EntryDate, TypeOrder, RefId;
END
