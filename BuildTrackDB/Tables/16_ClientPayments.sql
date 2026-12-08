CREATE TABLE dbo.ClientPayments (
    ClientPaymentId INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceId INT NOT NULL REFERENCES dbo.Invoices(InvoiceId),
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentMode NVARCHAR(20) NOT NULL CHECK (PaymentMode IN ('Cash', 'UPI', 'Bank', 'Cheque')),
    ReferenceNo NVARCHAR(50) NULL,
    Notes NVARCHAR(255) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME())
);
