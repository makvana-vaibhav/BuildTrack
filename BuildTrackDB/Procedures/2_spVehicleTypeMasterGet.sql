CREATE OR ALTER PROCEDURE dbo.spVehicleTypeMasterGet
    @VehicleTypeId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @VehicleTypeId IS NOT NULL
        SELECT * FROM dbo.VehicleTypeMaster WHERE VehicleTypeId = @VehicleTypeId;
    ELSE
        SELECT * FROM dbo.VehicleTypeMaster ORDER BY TypeName;
END
