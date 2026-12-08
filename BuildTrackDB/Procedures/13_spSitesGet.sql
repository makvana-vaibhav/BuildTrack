-- Owner: call with no filters. Supervisor: pass @SupervisorUserId to see only their own sites.
-- LatestProgress comes from the most recent SiteProgress row.
CREATE OR ALTER PROCEDURE dbo.spSitesGet
    @SiteId INT = NULL,
    @ClientId INT = NULL,
    @SupervisorUserId INT = NULL,
    @Status NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SiteId, s.ClientId, c.ClientName, s.SiteName, s.Location, s.ContractValue,
           s.StartDate, s.EndDate, s.SupervisorUserId, u.FullName AS SupervisorName, s.Status,
           ISNULL((SELECT TOP 1 p.ProgressPercent FROM dbo.SiteProgress p
                   WHERE p.SiteId = s.SiteId ORDER BY p.ProgressDate DESC, p.ProgressId DESC), 0) AS LatestProgress,
           s.CreatedAt, s.UpdatedAt
    FROM dbo.Sites s
    JOIN dbo.Clients c ON c.ClientId = s.ClientId
    LEFT JOIN dbo.Users u ON u.UserId = s.SupervisorUserId
    WHERE (@SiteId IS NULL OR s.SiteId = @SiteId)
      AND (@ClientId IS NULL OR s.ClientId = @ClientId)
      AND (@SupervisorUserId IS NULL OR s.SupervisorUserId = @SupervisorUserId)
      AND (@Status IS NULL OR s.Status = @Status)
    ORDER BY s.SiteName;
END
