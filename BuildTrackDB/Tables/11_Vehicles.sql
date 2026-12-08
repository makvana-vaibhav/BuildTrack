-- Rate is per trip or per hour depending on the vehicle type's BillingUnit.
-- Readings are km (trucks) or engine hours (machines).
CREATE TABLE dbo.Vehicles (
    VehicleId INT IDENTITY(1,1) PRIMARY KEY,
    VehicleTypeId INT NOT NULL REFERENCES dbo.VehicleTypeMaster(VehicleTypeId),
    VehicleNumber NVARCHAR(20) NOT NULL UNIQUE,
    ModelName NVARCHAR(100) NULL,
    DriverUserId INT NULL REFERENCES dbo.Users(UserId),
    SiteId INT NULL REFERENCES dbo.Sites(SiteId),
    Rate DECIMAL(10,2) NOT NULL,
    CurrentReading DECIMAL(10,2) NOT NULL DEFAULT (0),
    ServiceInterval DECIMAL(10,2) NULL,
    LastServiceReading DECIMAL(10,2) NOT NULL DEFAULT (0),
    ExpectedFuelAverage DECIMAL(6,2) NULL,
    InsuranceExpiry DATE NULL,
    PUCExpiry DATE NULL,
    FitnessExpiry DATE NULL,
    PermitExpiry DATE NULL,
    IsActive BIT NOT NULL DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
