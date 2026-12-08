-- Returns the user row so the API can check the password with BCrypt.
-- Returns no rows when the phone number is unknown or the account is inactive.
CREATE OR ALTER PROCEDURE dbo.spLogin
    @PhoneNumber NVARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @UserId INT;
    SELECT @UserId = UserId FROM dbo.Users WHERE PhoneNumber = @PhoneNumber AND IsActive = 1;

    IF @UserId IS NOT NULL
        UPDATE dbo.Users SET LastLoginAt = SYSUTCDATETIME() WHERE UserId = @UserId;

    SELECT u.UserId, u.FullName, u.Email, u.PasswordHash, r.RoleName
    FROM dbo.Users u
    JOIN dbo.RoleMaster r ON r.RoleId = u.RoleId
    WHERE u.UserId = @UserId;
END
