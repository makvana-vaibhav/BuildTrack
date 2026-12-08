CREATE OR ALTER PROCEDURE dbo.spExpenseCategoryMasterManage
    @Action NVARCHAR(10),
    @ExpenseCategoryId INT = NULL,
    @CategoryName NVARCHAR(50) = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.ExpenseCategoryMaster (CategoryName, IsActive) VALUES (@CategoryName, @IsActive);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS ExpenseCategoryId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.ExpenseCategoryMaster
            SET CategoryName = @CategoryName, IsActive = @IsActive, UpdatedAt = SYSUTCDATETIME()
            WHERE ExpenseCategoryId = @ExpenseCategoryId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS ExpenseCategoryId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.ExpenseCategoryMaster WHERE ExpenseCategoryId = @ExpenseCategoryId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS ExpenseCategoryId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS ExpenseCategoryId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS ExpenseCategoryId;
    END CATCH
END
