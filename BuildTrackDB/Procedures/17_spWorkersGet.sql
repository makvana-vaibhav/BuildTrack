CREATE OR ALTER PROCEDURE dbo.spWorkersGet
    @WorkerId INT = NULL,
    @SiteId INT = NULL,
    @IsActive BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT w.WorkerId, w.FullName, w.PhoneNumber, w.Skill, w.DailyWage, w.SiteId, s.SiteName,
           w.IsActive, w.CreatedAt, w.UpdatedAt
    FROM dbo.Workers w
    LEFT JOIN dbo.Sites s ON s.SiteId = w.SiteId
    WHERE (@WorkerId IS NULL OR w.WorkerId = @WorkerId)
      AND (@SiteId IS NULL OR w.SiteId = @SiteId)
      AND (@IsActive IS NULL OR w.IsActive = @IsActive)
    ORDER BY w.FullName;
END
