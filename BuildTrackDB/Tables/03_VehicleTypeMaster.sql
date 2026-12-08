-- Truck, JCB, Tractor, Roller. BillingUnit decides how the vehicle earns: per Trip or per Hour.
CREATE TABLE dbo.VehicleTypeMaster (
    VehicleTypeId INT IDENTITY(1,1) PRIMARY KEY,
    TypeName NVARCHAR(50) NOT NULL UNIQUE,
    BillingUnit NVARCHAR(10) NOT NULL CHECK (BillingUnit IN ('Trip', 'Hour')),
    IsActive BIT NOT NULL DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
