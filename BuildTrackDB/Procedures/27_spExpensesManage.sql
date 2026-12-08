-- SiteId and/or VehicleId can be sent. FuelLitres is only for diesel entries.
CREATE OR ALTER PROCEDURE dbo.spExpensesManage
    @Action NVARCHAR(10),
    @ExpenseId INT = NULL,
    @ExpenseCategoryId INT = NULL,
    @ExpenseDate DATE = NULL,
    @Amount DECIMAL(12,2) = NULL,
    @SiteId INT = NULL,
    @VehicleId INT = NULL,
    @FuelLitres DECIMAL(8,2) = NULL,
    @Notes NVARCHAR(255) = NULL,
    @BillPhotoPath NVARCHAR(255) = NULL,
    @AddedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Expenses (ExpenseCategoryId, ExpenseDate, Amount, SiteId, VehicleId, FuelLitres, Notes, BillPhotoPath, AddedByUserId)
            VALUES (@ExpenseCategoryId, @ExpenseDate, @Amount, @SiteId, @VehicleId, @FuelLitres, @Notes, @BillPhotoPath, @AddedByUserId);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS ExpenseId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Expenses
            SET ExpenseCategoryId = @ExpenseCategoryId, ExpenseDate = @ExpenseDate, Amount = @Amount, SiteId = @SiteId,
                VehicleId = @VehicleId, FuelLitres = @FuelLitres, Notes = @Notes, BillPhotoPath = @BillPhotoPath,
                UpdatedAt = SYSUTCDATETIME()
            WHERE ExpenseId = @ExpenseId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS ExpenseId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Expenses WHERE ExpenseId = @ExpenseId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS ExpenseId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS ExpenseId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS ExpenseId;
    END CATCH
END
