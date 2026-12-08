# BuildTrack Database – BuildTrackDB

SQL Server scripts for BuildTrack. The API only talks to the database through stored procedures
(same approach as Aarogyam). Table design is in `../DOCS/BuildTrack_Project_Submission.md`.

## Folders

| Folder | What is inside |
|---|---|
| `CreateDatabase.sql` | Creates the `BuildTrackDB` database |
| `Tables/` | 16 `CREATE TABLE` scripts, numbered in the order they must run (foreign keys) |
| `Functions/` | `fnDayWage` – value of one attendance day |
| `Procedures/` | 42 stored procedures, numbered |
| `SampleData/` | Roles, vehicle types and expense categories the app needs |
| `deploy.sh` | Runs one folder against a database using `sqlcmd` |

## Order to set up a new database

```bash
# 1. create the database (once)
sqlcmd -S localhost -U SA -P '<password>' -C -i CreateDatabase.sql

# 2. then, one folder at a time
./deploy.sh Tables      -S localhost -d BuildTrackDB -U SA -P '<password>'
./deploy.sh Functions   -S localhost -d BuildTrackDB -U SA -P '<password>'
./deploy.sh Procedures  -S localhost -d BuildTrackDB -U SA -P '<password>'
./deploy.sh SampleData  -S localhost -d BuildTrackDB -U SA -P '<password>'
```

Functions and Procedures use `CREATE OR ALTER`, so they can be re-run any time after a change.
Tables and SampleData are meant to run once on an empty database.

## Stored procedure types

Every table has the same two kinds of procedure, as in Aarogyam:

- **`spXxxManage`** – `@Action` is `'INSERT'`, `'UPDATE'` or `'DELETE'`.
  Returns one row: `Success` (1/0), `Message`, and the new id on INSERT.
- **`spXxxGet`** – select. Optional filters; send `NULL` (or leave out) for "all".

| Area | Procedures |
|---|---|
| Masters | `spRoleMasterGet`, `spVehicleTypeMasterManage/Get`, `spExpenseCategoryMasterManage/Get` |
| Users | `spUsersManage/Get`, `spUsersSetPassword`, `spLogin` |
| Clients & sites | `spClientsManage/Get`, `spSitesManage/Get`, `spSiteProgressManage/Get` |
| Workers | `spWorkersManage/Get`, `spAttendanceManage/Get`, `spSalaryManage/Get`, `spWageSummaryGet` |
| Vehicles | `spVehiclesManage/Get`, `spVehicleUsageManage/Get`, `spExpensesManage/Get`, `spMaintenanceRecordsManage/Get` |
| Billing | `spInvoicesManage/Get`, `spClientPaymentsManage/Get`, `spClientLedgerGet` |
| Dashboard & reports | `spAlertsGet`, `spDashboardStats`, `spReportSiteProfitLoss`, `spReportVehicleProfitLoss`, `spReportMonthlyLabourCost`, `spReportFuelEfficiency`, `spReportClientOutstanding` |

## Role-based filtering

Role checks happen in the API; the procedures just accept filters:

- Supervisor sees only their sites: `spSitesGet @SupervisorUserId = <id>`
- Driver sees only their vehicle: `spVehiclesGet @DriverUserId = <id>`

## How the main calculations work

- **Attendance:** `spAttendanceManage 'INSERT'` saves one row per worker per day (saving again the same day updates it) and copies the worker's current daily wage into the row.
- **Day value** (`fnDayWage`): Present = wage, Half Day = wage / 2, Absent = 0, Overtime = wage + overtime hours x wage / 8.
- **Wages** (`spWageSummaryGet`): Earned = sum of day values; Pending = Earned - Advances - Salary paid.
- **Vehicle income:** `Amount = Quantity x Rate` in `spVehicleUsageManage` (trips or hours).
- **Invoices:** `TotalAmount = Amount + tax`; Paid / Pending / Status come from `ClientPayments` in `spInvoicesGet`.
- **Alerts:** worked out when `spAlertsGet` is called – nothing runs in the background.

## First login

Create the first Owner user after running `SampleData` (RoleId 1 = Owner). `PasswordHash` must be a BCrypt hash
(the API uses BCrypt.Net); you can generate one with the same helper tool used in Aarogyam.
