CREATE TABLE dbo.Sites (
    SiteId INT IDENTITY(1,1) PRIMARY KEY,
    ClientId INT NOT NULL REFERENCES dbo.Clients(ClientId),
    SiteName NVARCHAR(150) NOT NULL,
    Location NVARCHAR(255) NOT NULL,
    ContractValue DECIMAL(12,2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NULL,
    SupervisorUserId INT NULL REFERENCES dbo.Users(UserId),
    Status NVARCHAR(20) NOT NULL DEFAULT ('Active') CHECK (Status IN ('Active', 'On Hold', 'Completed')),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
