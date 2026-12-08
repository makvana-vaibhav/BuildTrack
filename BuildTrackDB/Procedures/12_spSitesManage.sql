CREATE OR ALTER PROCEDURE dbo.spSitesManage
    @Action NVARCHAR(10),
    @SiteId INT = NULL,
    @ClientId INT = NULL,
    @SiteName NVARCHAR(150) = NULL,
    @Location NVARCHAR(255) = NULL,
    @ContractValue DECIMAL(12,2) = NULL,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @SupervisorUserId INT = NULL,
    @Status NVARCHAR(20) = 'Active'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Sites (ClientId, SiteName, Location, ContractValue, StartDate, EndDate, SupervisorUserId, Status)
            VALUES (@ClientId, @SiteName, @Location, @ContractValue, @StartDate, @EndDate, @SupervisorUserId, @Status);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS SiteId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Sites
            SET ClientId = @ClientId, SiteName = @SiteName, Location = @Location, ContractValue = @ContractValue,
                StartDate = @StartDate, EndDate = @EndDate, SupervisorUserId = @SupervisorUserId,
                Status = @Status, UpdatedAt = SYSUTCDATETIME()
            WHERE SiteId = @SiteId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS SiteId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Sites WHERE SiteId = @SiteId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS SiteId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS SiteId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS SiteId;
    END CATCH
END
