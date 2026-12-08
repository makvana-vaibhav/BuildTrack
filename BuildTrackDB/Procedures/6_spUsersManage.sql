-- The password is not changed here; use spUsersSetPassword.
-- INSERT needs a ready-made PasswordHash (the API hashes it with BCrypt).
CREATE OR ALTER PROCEDURE dbo.spUsersManage
    @Action NVARCHAR(10),
    @UserId INT = NULL,
    @RoleId INT = NULL,
    @FullName NVARCHAR(100) = NULL,
    @PhoneNumber NVARCHAR(15) = NULL,
    @Email NVARCHAR(256) = NULL,
    @PasswordHash NVARCHAR(255) = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Users (RoleId, FullName, PhoneNumber, Email, PasswordHash, IsActive)
            VALUES (@RoleId, @FullName, @PhoneNumber, @Email, @PasswordHash, @IsActive);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS UserId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Users
            SET RoleId = @RoleId, FullName = @FullName, PhoneNumber = @PhoneNumber, Email = @Email,
                IsActive = @IsActive, UpdatedAt = SYSUTCDATETIME()
            WHERE UserId = @UserId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS UserId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            IF EXISTS (
                SELECT 1 FROM dbo.Users u
                JOIN dbo.RoleMaster r ON u.RoleId = r.RoleId
                WHERE u.UserId = @UserId AND r.RoleName = 'Owner'
            )
                SELECT 0 AS Success, 'Owner accounts cannot be deleted.' AS Message, NULL AS UserId;
            ELSE
            BEGIN
                DELETE FROM dbo.Users WHERE UserId = @UserId;
                SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS UserId;
            END
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS UserId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS UserId;
    END CATCH
END
