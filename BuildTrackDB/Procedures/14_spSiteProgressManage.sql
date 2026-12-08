CREATE OR ALTER PROCEDURE dbo.spSiteProgressManage
    @Action NVARCHAR(10),
    @ProgressId INT = NULL,
    @SiteId INT = NULL,
    @ProgressDate DATE = NULL,
    @ProgressPercent INT = NULL,
    @Notes NVARCHAR(500) = NULL,
    @PhotoPath NVARCHAR(255) = NULL,
    @AddedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.SiteProgress (SiteId, ProgressDate, ProgressPercent, Notes, PhotoPath, AddedByUserId)
            VALUES (@SiteId, @ProgressDate, @ProgressPercent, @Notes, @PhotoPath, @AddedByUserId);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS ProgressId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.SiteProgress
            SET ProgressDate = @ProgressDate, ProgressPercent = @ProgressPercent, Notes = @Notes, PhotoPath = @PhotoPath
            WHERE ProgressId = @ProgressId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS ProgressId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.SiteProgress WHERE ProgressId = @ProgressId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS ProgressId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS ProgressId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS ProgressId;
    END CATCH
END
