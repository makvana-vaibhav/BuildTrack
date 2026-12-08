-- Diesel, Repair, Spare Parts, Tyres, Material, Transport, Other
CREATE TABLE dbo.ExpenseCategoryMaster (
    ExpenseCategoryId INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(50) NOT NULL UNIQUE,
    IsActive BIT NOT NULL DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
