CREATE OR ALTER PROCEDURE dbo.spExpenseCategoryMasterGet
    @ExpenseCategoryId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ExpenseCategoryId IS NOT NULL
        SELECT * FROM dbo.ExpenseCategoryMaster WHERE ExpenseCategoryId = @ExpenseCategoryId;
    ELSE
        SELECT * FROM dbo.ExpenseCategoryMaster ORDER BY CategoryName;
END
