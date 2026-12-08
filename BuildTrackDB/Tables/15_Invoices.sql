-- One invoice = one bill for a site. Paid / Pending / Status are calculated from ClientPayments.
CREATE TABLE dbo.Invoices (
    InvoiceId INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceNumber NVARCHAR(30) NOT NULL UNIQUE,
    SiteId INT NOT NULL REFERENCES dbo.Sites(SiteId),
    InvoiceDate DATE NOT NULL,
    DueDate DATE NULL,
    Description NVARCHAR(500) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    TaxPercent DECIMAL(5,2) NOT NULL DEFAULT (0),
    TotalAmount DECIMAL(12,2) NOT NULL,
    CreatedByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL
);
