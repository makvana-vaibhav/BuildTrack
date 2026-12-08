-- One row per worker per day. DailyWage is copied from Workers at the time of marking,
-- so a later wage change does not change old days.
CREATE TABLE dbo.Attendance (
    AttendanceId INT IDENTITY(1,1) PRIMARY KEY,
    WorkerId INT NOT NULL REFERENCES dbo.Workers(WorkerId),
    SiteId INT NOT NULL REFERENCES dbo.Sites(SiteId),
    AttendanceDate DATE NOT NULL,
    Status NVARCHAR(10) NOT NULL CHECK (Status IN ('Present', 'Absent', 'Half Day', 'Overtime')),
    OvertimeHours DECIMAL(4,1) NOT NULL DEFAULT (0),
    DailyWage DECIMAL(10,2) NOT NULL,
    MarkedByUserId INT NOT NULL REFERENCES dbo.Users(UserId),
    CreatedAt DATETIME2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NULL,
    CONSTRAINT UQ_Attendance_Worker_Date UNIQUE (WorkerId, AttendanceDate)
);
