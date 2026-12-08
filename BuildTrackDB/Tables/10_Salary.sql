-- Advances given to a worker and salary paid to a worker.
CREATE TABLE dbo.Salary (
    SalaryId INT IDENTITY(1,1) PRIMARY KEY,
    WorkerId INT NOT NULL REFERENCES dbo.Workers(WorkerId),
    PaymentDate DATE NOT NULL,
    PaymentType NVARCHAR(10) NOT NULL CHECK (PaymentType IN ('Advance', 'Salary')),
    Amount DECIMAL(10,2) NOT NULL,
    Notes NVARCHAR(255) NULL,
    PaidByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME())
);
