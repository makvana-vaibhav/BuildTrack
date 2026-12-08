CREATE OR ALTER PROCEDURE dbo.spClientsGet
    @ClientId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @ClientId IS NOT NULL
        SELECT * FROM dbo.Clients WHERE ClientId = @ClientId;
    ELSE
        SELECT * FROM dbo.Clients ORDER BY ClientName;
END
