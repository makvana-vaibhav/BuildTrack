CREATE TABLE dbo.SiteProgress (
    ProgressId INT IDENTITY(1,1) PRIMARY KEY,
    SiteId INT NOT NULL REFERENCES dbo.Sites(SiteId),
    ProgressDate DATE NOT NULL,
    ProgressPercent INT NOT NULL CHECK (ProgressPercent BETWEEN 0 AND 100),
    Notes NVARCHAR(500) NULL,
    PhotoPath NVARCHAR(255) NULL,
    AddedByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME())
);
