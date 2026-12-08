-- Roles are fixed (Owner, Supervisor, Driver), so there is no Manage procedure.
CREATE OR ALTER PROCEDURE dbo.spRoleMasterGet
    @RoleId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @RoleId IS NOT NULL
        SELECT * FROM dbo.RoleMaster WHERE RoleId = @RoleId;
    ELSE
        SELECT * FROM dbo.RoleMaster;
END
