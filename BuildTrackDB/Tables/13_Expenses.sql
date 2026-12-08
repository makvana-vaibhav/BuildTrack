-- Diesel, repair, parts, tyres, material, transport... SiteId and/or VehicleId can be filled.
-- FuelLitres is only used for diesel entries.
CREATE TABLE dbo.Expenses (
    ExpenseId INT IDENTITY(1,1) PRIMARY KEY,
    ExpenseCategoryId INT NOT NULL REFERENCES dbo.ExpenseCategoryMaster(ExpenseCategoryId),
    ExpenseDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    SiteId INT NULL REFERENCES dbo.Sites(SiteId),
    VehicleId INT NULL REFERENCES dbo.Vehicles(VehicleId),
    FuelLitres DECIMAL(8,2) NULL,
    Notes NVARCHAR(255) NULL,
    BillPhotoPath NVARCHAR(255) NULL,
    AddedByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
