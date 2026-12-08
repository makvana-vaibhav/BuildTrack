-- A payment cannot be more than what is still pending on the invoice.
CREATE OR ALTER PROCEDURE dbo.spClientPaymentsManage
    @Action NVARCHAR(10),
    @ClientPaymentId INT = NULL,
    @InvoiceId INT = NULL,
    @PaymentDate DATE = NULL,
    @Amount DECIMAL(12,2) = NULL,
    @PaymentMode NVARCHAR(20) = NULL,
    @ReferenceNo NVARCHAR(50) = NULL,
    @Notes NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action IN ('INSERT', 'UPDATE')
        BEGIN
            DECLARE @Pending DECIMAL(12,2);
            SELECT @Pending = i.TotalAmount - ISNULL(SUM(cp.Amount), 0)
            FROM dbo.Invoices i
            LEFT JOIN dbo.ClientPayments cp ON cp.InvoiceId = i.InvoiceId AND cp.ClientPaymentId <> ISNULL(@ClientPaymentId, 0)
            WHERE i.InvoiceId = @InvoiceId
            GROUP BY i.TotalAmount;

            IF @Pending IS NULL
            BEGIN
                SELECT 0 AS Success, 'Invoice not found.' AS Message, NULL AS ClientPaymentId;
                RETURN;
            END
            IF @Amount > @Pending
            BEGIN
                SELECT 0 AS Success, 'Payment is more than the pending amount.' AS Message, NULL AS ClientPaymentId;
                RETURN;
            END
        END

        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.ClientPayments (InvoiceId, PaymentDate, Amount, PaymentMode, ReferenceNo, Notes)
            VALUES (@InvoiceId, @PaymentDate, @Amount, @PaymentMode, @ReferenceNo, @Notes);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS ClientPaymentId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.ClientPayments
            SET PaymentDate = @PaymentDate, Amount = @Amount, PaymentMode = @PaymentMode,
                ReferenceNo = @ReferenceNo, Notes = @Notes
            WHERE ClientPaymentId = @ClientPaymentId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS ClientPaymentId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.ClientPayments WHERE ClientPaymentId = @ClientPaymentId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS ClientPaymentId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS ClientPaymentId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS ClientPaymentId;
    END CATCH
END
