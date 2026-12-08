-- Used for "change password" and for the owner resetting someone's password.
CREATE OR ALTER PROCEDURE dbo.spUsersSetPassword
    @UserId INT,
    @PasswordHash NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Users SET PasswordHash = @PasswordHash, UpdatedAt = SYSUTCDATETIME() WHERE UserId = @UserId;
    SELECT CASE WHEN @@ROWCOUNT > 0 THEN 1 ELSE 0 END AS Success,
           CASE WHEN @@ROWCOUNT > 0 THEN 'Password updated.' ELSE 'User not found.' END AS Message;
END
