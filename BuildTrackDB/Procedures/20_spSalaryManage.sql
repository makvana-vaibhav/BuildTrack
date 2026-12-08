-- PaymentType is 'Advance' (given during the month) or 'Salary' (paid at settlement).
CREATE OR ALTER PROCEDURE dbo.spSalaryManage
    @Action NVARCHAR(10),
    @SalaryId INT = NULL,
    @WorkerId INT = NULL,
    @PaymentDate DATE = NULL,
    @PaymentType NVARCHAR(10) = NULL,
    @Amount DECIMAL(10,2) = NULL,
    @Notes NVARCHAR(255) = NULL,
    @PaidByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Salary (WorkerId, PaymentDate, PaymentType, Amount, Notes, PaidByUserId)
            VALUES (@WorkerId, @PaymentDate, @PaymentType, @Amount, @Notes, @PaidByUserId);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS SalaryId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Salary
            SET PaymentDate = @PaymentDate, PaymentType = @PaymentType, Amount = @Amount, Notes = @Notes
            WHERE SalaryId = @SalaryId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS SalaryId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Salary WHERE SalaryId = @SalaryId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS SalaryId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS SalaryId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS SalaryId;
    END CATCH
END
