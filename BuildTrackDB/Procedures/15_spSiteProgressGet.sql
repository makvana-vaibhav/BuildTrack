-- Timeline of a site, newest first.
CREATE OR ALTER PROCEDURE dbo.spSiteProgressGet
    @SiteId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.ProgressId, p.SiteId, p.ProgressDate, p.ProgressPercent, p.Notes, p.PhotoPath,
           p.AddedByUserId, u.FullName AS AddedByName, p.CreatedAt
    FROM dbo.SiteProgress p
    JOIN dbo.Users u ON u.UserId = p.AddedByUserId
    WHERE p.SiteId = @SiteId
    ORDER BY p.ProgressDate DESC, p.ProgressId DESC;
END
