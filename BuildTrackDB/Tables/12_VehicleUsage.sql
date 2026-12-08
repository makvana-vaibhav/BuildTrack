-- Trips (trucks) or working hours (machines). Either SiteId (our own site) or RentedTo (outside party) is filled.
CREATE TABLE dbo.VehicleUsage (
    UsageId INT IDENTITY(1,1) PRIMARY KEY,
    VehicleId INT NOT NULL REFERENCES dbo.Vehicles(VehicleId),
    UsageDate DATE NOT NULL,
    DriverUserId INT NULL REFERENCES dbo.Users(UserId),
    SiteId INT NULL REFERENCES dbo.Sites(SiteId),
    RentedTo NVARCHAR(150) NULL,
    Quantity DECIMAL(8,2) NOT NULL,
    Rate DECIMAL(10,2) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    StartReading DECIMAL(10,2) NULL,
    EndReading DECIMAL(10,2) NULL,
    Notes NVARCHAR(255) NULL,
    AddedByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
