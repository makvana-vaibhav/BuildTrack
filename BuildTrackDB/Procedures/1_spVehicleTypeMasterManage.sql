CREATE OR ALTER PROCEDURE dbo.spVehicleTypeMasterManage
    @Action NVARCHAR(10),
    @VehicleTypeId INT = NULL,
    @TypeName NVARCHAR(50) = NULL,
    @BillingUnit NVARCHAR(10) = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.VehicleTypeMaster (TypeName, BillingUnit, IsActive) VALUES (@TypeName, @BillingUnit, @IsActive);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS VehicleTypeId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.VehicleTypeMaster
            SET TypeName = @TypeName, BillingUnit = @BillingUnit, IsActive = @IsActive, UpdatedAt = SYSUTCDATETIME()
            WHERE VehicleTypeId = @VehicleTypeId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS VehicleTypeId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.VehicleTypeMaster WHERE VehicleTypeId = @VehicleTypeId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS VehicleTypeId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS VehicleTypeId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS VehicleTypeId;
    END CATCH
END
