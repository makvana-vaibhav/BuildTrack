-- Value of one attendance day.
-- Present = full wage, Half Day = half wage, Absent = 0,
-- Overtime = full wage + overtime hours at (wage / 8) per hour.
CREATE OR ALTER FUNCTION dbo.fnDayWage
(
    @Status NVARCHAR(10),
    @DailyWage DECIMAL(10,2),
    @OvertimeHours DECIMAL(4,1)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN CASE @Status
        WHEN 'Present'  THEN @DailyWage
        WHEN 'Half Day' THEN @DailyWage / 2
        WHEN 'Overtime' THEN @DailyWage + (@OvertimeHours * @DailyWage / 8)
        ELSE 0
    END;
END
