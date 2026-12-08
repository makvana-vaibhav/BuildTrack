CREATE TABLE dbo.MaintenanceRecords (
    MaintenanceId INT IDENTITY(1,1) PRIMARY KEY,
    VehicleId INT NOT NULL REFERENCES dbo.Vehicles(VehicleId),
    ServiceDate DATE NOT NULL,
    ReadingAtService DECIMAL(10,2) NOT NULL,
    WorkDone NVARCHAR(500) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL,
    GarageName NVARCHAR(150) NULL,
    BillPhotoPath NVARCHAR(255) NULL,
    AddedByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME())
);
