-- Amount = Quantity x Rate. If @Rate is not sent, the vehicle's default rate is used.
-- Either @SiteId (our own site) or @RentedTo (outside party) must be given.
-- On INSERT the vehicle's CurrentReading is moved forward to EndReading.
CREATE OR ALTER PROCEDURE dbo.spVehicleUsageManage
    @Action NVARCHAR(10),
    @UsageId INT = NULL,
    @VehicleId INT = NULL,
    @UsageDate DATE = NULL,
    @DriverUserId INT = NULL,
    @SiteId INT = NULL,
    @RentedTo NVARCHAR(150) = NULL,
    @Quantity DECIMAL(8,2) = NULL,
    @Rate DECIMAL(10,2) = NULL,
    @StartReading DECIMAL(10,2) = NULL,
    @EndReading DECIMAL(10,2) = NULL,
    @Notes NVARCHAR(255) = NULL,
    @AddedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action IN ('INSERT', 'UPDATE')
        BEGIN
            IF @SiteId IS NULL AND @RentedTo IS NULL
            BEGIN
                SELECT 0 AS Success, 'Select a site or enter who the vehicle is rented to.' AS Message, NULL AS UsageId;
                RETURN;
            END
            IF @Rate IS NULL
                SELECT @Rate = Rate FROM dbo.Vehicles WHERE VehicleId = @VehicleId;
        END

        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.VehicleUsage (VehicleId, UsageDate, DriverUserId, SiteId, RentedTo, Quantity, Rate, Amount,
                StartReading, EndReading, Notes, AddedByUserId)
            VALUES (@VehicleId, @UsageDate, @DriverUserId, @SiteId, @RentedTo, @Quantity, @Rate, @Quantity * @Rate,
                @StartReading, @EndReading, @Notes, @AddedByUserId);
            DECLARE @NewId INT = CAST(SCOPE_IDENTITY() AS INT);

            UPDATE dbo.Vehicles SET CurrentReading = @EndReading, UpdatedAt = SYSUTCDATETIME()
            WHERE VehicleId = @VehicleId AND @EndReading IS NOT NULL AND @EndReading > CurrentReading;

            SELECT 1 AS Success, 'Created.' AS Message, @NewId AS UsageId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.VehicleUsage
            SET UsageDate = @UsageDate, DriverUserId = @DriverUserId, SiteId = @SiteId, RentedTo = @RentedTo,
                Quantity = @Quantity, Rate = @Rate, Amount = @Quantity * @Rate,
                StartReading = @StartReading, EndReading = @EndReading, Notes = @Notes, UpdatedAt = SYSUTCDATETIME()
            WHERE UsageId = @UsageId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS UsageId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.VehicleUsage WHERE UsageId = @UsageId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS UsageId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS UsageId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS UsageId;
    END CATCH
END
