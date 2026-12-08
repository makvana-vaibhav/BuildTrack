-- Never returns PasswordHash. Filter by user or by role (e.g. all Supervisors / all Drivers).
CREATE OR ALTER PROCEDURE dbo.spUsersGet
    @UserId INT = NULL,
    @RoleId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, u.RoleId, r.RoleName, u.FullName, u.PhoneNumber, u.Email,
           u.IsActive, u.LastLoginAt, u.CreatedAt, u.UpdatedAt
    FROM dbo.Users u
    JOIN dbo.RoleMaster r ON r.RoleId = u.RoleId
    WHERE (@UserId IS NULL OR u.UserId = @UserId)
      AND (@RoleId IS NULL OR u.RoleId = @RoleId)
    ORDER BY u.FullName;
END
