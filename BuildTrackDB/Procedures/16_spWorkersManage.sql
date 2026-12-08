CREATE OR ALTER PROCEDURE dbo.spWorkersManage
    @Action NVARCHAR(10),
    @WorkerId INT = NULL,
    @FullName NVARCHAR(100) = NULL,
    @PhoneNumber NVARCHAR(15) = NULL,
    @Skill NVARCHAR(50) = NULL,
    @DailyWage DECIMAL(10,2) = NULL,
    @SiteId INT = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Workers (FullName, PhoneNumber, Skill, DailyWage, SiteId, IsActive)
            VALUES (@FullName, @PhoneNumber, @Skill, @DailyWage, @SiteId, @IsActive);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS WorkerId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Workers
            SET FullName = @FullName, PhoneNumber = @PhoneNumber, Skill = @Skill, DailyWage = @DailyWage,
                SiteId = @SiteId, IsActive = @IsActive, UpdatedAt = SYSUTCDATETIME()
            WHERE WorkerId = @WorkerId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS WorkerId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            -- A worker with attendance or salary history cannot be deleted; mark inactive instead.
            DELETE FROM dbo.Workers WHERE WorkerId = @WorkerId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS WorkerId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS WorkerId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS WorkerId;
    END CATCH
END
