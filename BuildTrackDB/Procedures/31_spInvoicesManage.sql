-- TotalAmount = Amount + tax. If @InvoiceNumber is not sent, one is generated like INV-2026-0007.
-- An invoice that already has payments cannot be deleted (the foreign key blocks it).
CREATE OR ALTER PROCEDURE dbo.spInvoicesManage
    @Action NVARCHAR(10),
    @InvoiceId INT = NULL,
    @InvoiceNumber NVARCHAR(30) = NULL,
    @SiteId INT = NULL,
    @InvoiceDate DATE = NULL,
    @DueDate DATE = NULL,
    @Description NVARCHAR(500) = NULL,
    @Amount DECIMAL(12,2) = NULL,
    @TaxPercent DECIMAL(5,2) = 0,
    @CreatedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            IF @InvoiceNumber IS NULL
                SET @InvoiceNumber = 'INV-' + CAST(YEAR(@InvoiceDate) AS NVARCHAR(4)) + '-'
                    + RIGHT('0000' + CAST(ISNULL((SELECT MAX(InvoiceId) FROM dbo.Invoices), 0) + 1 AS NVARCHAR(10)), 4);

            INSERT INTO dbo.Invoices (InvoiceNumber, SiteId, InvoiceDate, DueDate, Description, Amount, TaxPercent, TotalAmount, CreatedByUserId)
            VALUES (@InvoiceNumber, @SiteId, @InvoiceDate, @DueDate, @Description, @Amount, @TaxPercent,
                    @Amount + (@Amount * @TaxPercent / 100), @CreatedByUserId);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS InvoiceId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Invoices
            SET SiteId = @SiteId, InvoiceDate = @InvoiceDate, DueDate = @DueDate, Description = @Description,
                Amount = @Amount, TaxPercent = @TaxPercent, TotalAmount = @Amount + (@Amount * @TaxPercent / 100),
                UpdatedAt = SYSUTCDATETIME()
            WHERE InvoiceId = @InvoiceId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS InvoiceId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Invoices WHERE InvoiceId = @InvoiceId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS InvoiceId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS InvoiceId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS InvoiceId;
    END CATCH
END
