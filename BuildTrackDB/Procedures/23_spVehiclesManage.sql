CREATE OR ALTER PROCEDURE dbo.spVehiclesManage
    @Action NVARCHAR(10),
    @VehicleId INT = NULL,
    @VehicleTypeId INT = NULL,
    @VehicleNumber NVARCHAR(20) = NULL,
    @ModelName NVARCHAR(100) = NULL,
    @DriverUserId INT = NULL,
    @SiteId INT = NULL,
    @Rate DECIMAL(10,2) = NULL,
    @CurrentReading DECIMAL(10,2) = 0,
    @ServiceInterval DECIMAL(10,2) = NULL,
    @LastServiceReading DECIMAL(10,2) = 0,
    @ExpectedFuelAverage DECIMAL(6,2) = NULL,
    @InsuranceExpiry DATE = NULL,
    @PUCExpiry DATE = NULL,
    @FitnessExpiry DATE = NULL,
    @PermitExpiry DATE = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Vehicles (VehicleTypeId, VehicleNumber, ModelName, DriverUserId, SiteId, Rate, CurrentReading,
                ServiceInterval, LastServiceReading, ExpectedFuelAverage, InsuranceExpiry, PUCExpiry, FitnessExpiry, PermitExpiry, IsActive)
            VALUES (@VehicleTypeId, @VehicleNumber, @ModelName, @DriverUserId, @SiteId, @Rate, @CurrentReading,
                @ServiceInterval, @LastServiceReading, @ExpectedFuelAverage, @InsuranceExpiry, @PUCExpiry, @FitnessExpiry, @PermitExpiry, @IsActive);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS VehicleId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Vehicles
            SET VehicleTypeId = @VehicleTypeId, VehicleNumber = @VehicleNumber, ModelName = @ModelName,
                DriverUserId = @DriverUserId, SiteId = @SiteId, Rate = @Rate, CurrentReading = @CurrentReading,
                ServiceInterval = @ServiceInterval, LastServiceReading = @LastServiceReading,
                ExpectedFuelAverage = @ExpectedFuelAverage, InsuranceExpiry = @InsuranceExpiry, PUCExpiry = @PUCExpiry,
                FitnessExpiry = @FitnessExpiry, PermitExpiry = @PermitExpiry, IsActive = @IsActive,
                UpdatedAt = SYSUTCDATETIME()
            WHERE VehicleId = @VehicleId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS VehicleId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Vehicles WHERE VehicleId = @VehicleId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS VehicleId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS VehicleId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS VehicleId;
    END CATCH
END
