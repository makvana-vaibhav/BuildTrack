CREATE OR ALTER PROCEDURE dbo.spClientsManage
    @Action NVARCHAR(10),
    @ClientId INT = NULL,
    @ClientName NVARCHAR(150) = NULL,
    @PhoneNumber NVARCHAR(15) = NULL,
    @Email NVARCHAR(256) = NULL,
    @Address NVARCHAR(255) = NULL,
    @GSTNumber NVARCHAR(15) = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Action = 'INSERT'
        BEGIN
            INSERT INTO dbo.Clients (ClientName, PhoneNumber, Email, Address, GSTNumber, IsActive)
            VALUES (@ClientName, @PhoneNumber, @Email, @Address, @GSTNumber, @IsActive);
            SELECT 1 AS Success, 'Created.' AS Message, CAST(SCOPE_IDENTITY() AS INT) AS ClientId;
        END
        ELSE IF @Action = 'UPDATE'
        BEGIN
            UPDATE dbo.Clients
            SET ClientName = @ClientName, PhoneNumber = @PhoneNumber, Email = @Email, Address = @Address,
                GSTNumber = @GSTNumber, IsActive = @IsActive, UpdatedAt = SYSUTCDATETIME()
            WHERE ClientId = @ClientId;
            SELECT 1 AS Success, 'Updated.' AS Message, NULL AS ClientId;
        END
        ELSE IF @Action = 'DELETE'
        BEGIN
            DELETE FROM dbo.Clients WHERE ClientId = @ClientId;
            SELECT 1 AS Success, 'Deleted.' AS Message, NULL AS ClientId;
        END
        ELSE
        BEGIN
            SELECT 0 AS Success, 'Invalid action.' AS Message, NULL AS ClientId;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message, NULL AS ClientId;
    END CATCH
END
