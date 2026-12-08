# BuildTrack – Project Submission

| | | |
|---|---|---|
| **Project Title** | : | BuildTrack – Construction Contractor Management Portal |
| **Guide Name** | : | Prof. Akash N. Siddhpura |
| **Leader Name** | : | Vaibhav Makvana (24020201105) |
| **Member 1 Name** | : | Riya Bharadia (24020201016) |
| **Member 2 Name** | : | Gunja Desai (24020201040) |
| **Member 3 Name** | : | Sujal Domadiya (24020201046) |

---

## ABSTRACT

BuildTrack is a Construction Contractor Management Portal designed for small and mid-size contractors who handle many sites, heavy vehicles (trucks, JCBs, tractors, rollers) and daily-wage workers at the same time. Today most contractors manage everything through diaries, phone calls and WhatsApp. This leads to wage disputes, missed client bills, diesel misuse, and no clear idea of which site or machine is actually making money.

The proposed system replaces this paperwork with one digital platform. It records sites, worker attendance and advances, vehicle trips and working hours, expenses with bill photos, vehicle servicing, and client invoices and payments. From these records it automatically calculates worker wages, vehicle income, and the profit or loss of every site and machine.

BuildTrack includes role-based access for the Owner (Administrator), Site Supervisors and Drivers. The owner manages the complete business and views reports and alerts. Supervisors mark attendance and record daily activity for their assigned sites. Drivers log trips, working hours and fuel for their assigned vehicles.

The system is developed as a web application using ASP.NET Core and SQL Server. It can serve as a foundation for future features such as a mobile app, GPS tracking of vehicles, SMS/WhatsApp alerts and online payment collection.

---

## FUNCTIONALITY

### 1. Owner (Administrator) Functionalities

- **User Management:** Create supervisor and driver accounts, activate/deactivate users and reset passwords.
- **Master Data Management:** Manage vehicle types and expense categories.
- **Client & Site Management:** Add clients and sites with location, contract value and dates, assign a supervisor and track site status.
- **Worker Management:** Add workers with skill and daily wage, and assign them to sites.
- **Wage Management:** View wages calculated automatically from attendance and advances, generate wage slips (PDF) and record wage payments.
- **Vehicle Management:** Add vehicles, assign drivers and sites, set the rate per trip or per hour, and keep document expiry dates (Insurance, PUC, Fitness, Permit).
- **Maintenance Management:** Record servicing and repairs, and track when the next service is due by km or engine hours.
- **Billing & Payments:** Create client invoices (PDF, one bill per invoice), record payments received and view a separate ledger for every client.
- **Dashboard & Alerts:** View a business summary and alerts for document expiry, service due, idle machines, unusual diesel use and overdue client payments.
- **Reports:** View profit & loss for each site and each vehicle, monthly labour cost, fuel efficiency and client outstanding.

### 2. Site Supervisor Functionalities

- **Login & Profile:** Log in securely and change password.
- **Site Overview:** View assigned sites along with their workers and vehicles.
- **Attendance Management:** Mark daily attendance of workers as Present, Absent, Half Day or Overtime.
- **Advance Management:** Record advances given to workers.
- **Site Expense Management:** Add site expenses such as material and transport with bill photos.
- **Progress Updates:** Post site progress with notes, percentage complete and photos.
- **Machine Usage Entry:** Log trips or working hours of machines working at their site.

### 3. Driver / Operator Functionalities

- **Login & Profile:** Log in securely and change password.
- **Vehicle Details:** View the assigned vehicle, its current site, document expiry dates and next service due.
- **Trip / Hours Entry:** Log trips (truck) or working hours (JCB, roller, tractor) with meter reading.
- **Fuel & Repair Expenses:** Add diesel (with litres) and repair expenses with bill photos.

---

## Database Design – Data Dictionary

### 1. RoleMaster

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | RoleId | INT | PK, Identity |
| 2 | RoleName | NVARCHAR(50) | UNIQUE |
| 3 | CreatedAt | DATETIME2 | Default |

### 2. Users

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | UserId | INT | PK, Identity |
| 2 | RoleId | INT | FK → RoleMaster.RoleId |
| 3 | FullName | NVARCHAR(100) | NOT NULL |
| 4 | PhoneNumber | NVARCHAR(15) | UNIQUE |
| 5 | Email | NVARCHAR(256) | NULL |
| 6 | PasswordHash | NVARCHAR(255) | NOT NULL |
| 7 | IsActive | BIT | Default (1) |
| 8 | LastLoginAt | DATETIME2 | NULL |
| 9 | CreatedAt | DATETIME2 | Default |
| 10 | UpdatedAt | DATETIME2 | NULL |

### 3. VehicleTypeMaster

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | VehicleTypeId | INT | PK, Identity |
| 2 | TypeName | NVARCHAR(50) | UNIQUE |
| 3 | BillingUnit | NVARCHAR(10) | NOT NULL, CHECK (Trip / Hour) |
| 4 | IsActive | BIT | Default (1) |
| 5 | CreatedAt | DATETIME2 | Default |
| 6 | UpdatedAt | DATETIME2 | NULL |

### 4. ExpenseCategoryMaster

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | ExpenseCategoryId | INT | PK, Identity |
| 2 | CategoryName | NVARCHAR(50) | UNIQUE |
| 3 | IsActive | BIT | Default (1) |
| 4 | CreatedAt | DATETIME2 | Default |
| 5 | UpdatedAt | DATETIME2 | NULL |

### 5. Clients

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | ClientId | INT | PK, Identity |
| 2 | ClientName | NVARCHAR(150) | NOT NULL |
| 3 | PhoneNumber | NVARCHAR(15) | NOT NULL |
| 4 | Email | NVARCHAR(256) | NULL |
| 5 | Address | NVARCHAR(255) | NULL |
| 6 | GSTNumber | NVARCHAR(15) | NULL |
| 7 | IsActive | BIT | Default (1) |
| 8 | CreatedAt | DATETIME2 | Default |
| 9 | UpdatedAt | DATETIME2 | NULL |

### 6. Sites

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | SiteId | INT | PK, Identity |
| 2 | ClientId | INT | FK → Clients.ClientId |
| 3 | SiteName | NVARCHAR(150) | NOT NULL |
| 4 | Location | NVARCHAR(255) | NOT NULL |
| 5 | ContractValue | DECIMAL(12,2) | NOT NULL |
| 6 | StartDate | DATE | NOT NULL |
| 7 | EndDate | DATE | NULL |
| 8 | SupervisorUserId | INT | FK → Users.UserId, NULL |
| 9 | Status | NVARCHAR(20) | Default ('Active'), CHECK (Active / On Hold / Completed) |
| 10 | CreatedAt | DATETIME2 | Default |
| 11 | UpdatedAt | DATETIME2 | NULL |

### 7. SiteProgress

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | ProgressId | INT | PK, Identity |
| 2 | SiteId | INT | FK → Sites.SiteId |
| 3 | ProgressDate | DATE | NOT NULL |
| 4 | ProgressPercent | INT | CHECK (0 – 100) |
| 5 | Notes | NVARCHAR(500) | NULL |
| 6 | PhotoPath | NVARCHAR(255) | NULL |
| 7 | AddedByUserId | INT | FK → Users.UserId |
| 8 | CreatedAt | DATETIME2 | Default |

### 8. Workers

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | WorkerId | INT | PK, Identity |
| 2 | FullName | NVARCHAR(100) | NOT NULL |
| 3 | PhoneNumber | NVARCHAR(15) | NULL |
| 4 | Skill | NVARCHAR(50) | NOT NULL |
| 5 | DailyWage | DECIMAL(10,2) | NOT NULL |
| 6 | SiteId | INT | FK → Sites.SiteId, NULL |
| 7 | IsActive | BIT | Default (1) |
| 8 | CreatedAt | DATETIME2 | Default |
| 9 | UpdatedAt | DATETIME2 | NULL |

### 9. Attendance

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | AttendanceId | INT | PK, Identity |
| 2 | WorkerId | INT | FK → Workers.WorkerId |
| 3 | SiteId | INT | FK → Sites.SiteId |
| 4 | AttendanceDate | DATE | NOT NULL, UNIQUE (WorkerId, AttendanceDate) |
| 5 | Status | NVARCHAR(10) | CHECK (Present / Absent / Half Day / Overtime) |
| 6 | OvertimeHours | DECIMAL(4,1) | Default (0) |
| 7 | DailyWage | DECIMAL(10,2) | NOT NULL |
| 8 | MarkedByUserId | INT | FK → Users.UserId |
| 9 | CreatedAt | DATETIME2 | Default |
| 10 | UpdatedAt | DATETIME2 | NULL |

### 10. Salary

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | SalaryId | INT | PK, Identity |
| 2 | WorkerId | INT | FK → Workers.WorkerId |
| 3 | PaymentDate | DATE | NOT NULL |
| 4 | PaymentType | NVARCHAR(10) | CHECK (Advance / Salary) |
| 5 | Amount | DECIMAL(10,2) | NOT NULL |
| 6 | Notes | NVARCHAR(255) | NULL |
| 7 | PaidByUserId | INT | FK → Users.UserId |
| 8 | CreatedAt | DATETIME2 | Default |

### 11. Vehicles

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | VehicleId | INT | PK, Identity |
| 2 | VehicleTypeId | INT | FK → VehicleTypeMaster.VehicleTypeId |
| 3 | VehicleNumber | NVARCHAR(20) | UNIQUE |
| 4 | ModelName | NVARCHAR(100) | NULL |
| 5 | DriverUserId | INT | FK → Users.UserId, NULL |
| 6 | SiteId | INT | FK → Sites.SiteId, NULL |
| 7 | Rate | DECIMAL(10,2) | NOT NULL |
| 8 | CurrentReading | DECIMAL(10,2) | Default (0) |
| 9 | ServiceInterval | DECIMAL(10,2) | NULL |
| 10 | LastServiceReading | DECIMAL(10,2) | Default (0) |
| 11 | ExpectedFuelAverage | DECIMAL(6,2) | NULL |
| 12 | InsuranceExpiry | DATE | NULL |
| 13 | PUCExpiry | DATE | NULL |
| 14 | FitnessExpiry | DATE | NULL |
| 15 | PermitExpiry | DATE | NULL |
| 16 | IsActive | BIT | Default (1) |
| 17 | CreatedAt | DATETIME2 | Default |
| 18 | UpdatedAt | DATETIME2 | NULL |

### 12. VehicleUsage

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | UsageId | INT | PK, Identity |
| 2 | VehicleId | INT | FK → Vehicles.VehicleId |
| 3 | UsageDate | DATE | NOT NULL |
| 4 | DriverUserId | INT | FK → Users.UserId, NULL |
| 5 | SiteId | INT | FK → Sites.SiteId, NULL |
| 6 | RentedTo | NVARCHAR(150) | NULL |
| 7 | Quantity | DECIMAL(8,2) | NOT NULL |
| 8 | Rate | DECIMAL(10,2) | NOT NULL |
| 9 | Amount | DECIMAL(12,2) | NOT NULL |
| 10 | StartReading | DECIMAL(10,2) | NULL |
| 11 | EndReading | DECIMAL(10,2) | NULL |
| 12 | Notes | NVARCHAR(255) | NULL |
| 13 | AddedByUserId | INT | FK → Users.UserId |
| 14 | CreatedAt | DATETIME2 | Default |
| 15 | UpdatedAt | DATETIME2 | NULL |

### 13. Expenses

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | ExpenseId | INT | PK, Identity |
| 2 | ExpenseCategoryId | INT | FK → ExpenseCategoryMaster.ExpenseCategoryId |
| 3 | ExpenseDate | DATE | NOT NULL |
| 4 | Amount | DECIMAL(12,2) | NOT NULL |
| 5 | SiteId | INT | FK → Sites.SiteId, NULL |
| 6 | VehicleId | INT | FK → Vehicles.VehicleId, NULL |
| 7 | FuelLitres | DECIMAL(8,2) | NULL |
| 8 | Notes | NVARCHAR(255) | NULL |
| 9 | BillPhotoPath | NVARCHAR(255) | NULL |
| 10 | AddedByUserId | INT | FK → Users.UserId |
| 11 | CreatedAt | DATETIME2 | Default |
| 12 | UpdatedAt | DATETIME2 | NULL |

### 14. MaintenanceRecords

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | MaintenanceId | INT | PK, Identity |
| 2 | VehicleId | INT | FK → Vehicles.VehicleId |
| 3 | ServiceDate | DATE | NOT NULL |
| 4 | ReadingAtService | DECIMAL(10,2) | NOT NULL |
| 5 | WorkDone | NVARCHAR(500) | NOT NULL |
| 6 | Cost | DECIMAL(12,2) | NOT NULL |
| 7 | GarageName | NVARCHAR(150) | NULL |
| 8 | BillPhotoPath | NVARCHAR(255) | NULL |
| 9 | AddedByUserId | INT | FK → Users.UserId |
| 10 | CreatedAt | DATETIME2 | Default |

### 15. Invoices

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | InvoiceId | INT | PK, Identity |
| 2 | InvoiceNumber | NVARCHAR(30) | UNIQUE |
| 3 | SiteId | INT | FK → Sites.SiteId |
| 4 | InvoiceDate | DATE | NOT NULL |
| 5 | DueDate | DATE | NULL |
| 6 | Description | NVARCHAR(500) | NOT NULL |
| 7 | Amount | DECIMAL(12,2) | NOT NULL |
| 8 | TaxPercent | DECIMAL(5,2) | Default (0) |
| 9 | TotalAmount | DECIMAL(12,2) | NOT NULL |
| 10 | CreatedByUserId | INT | FK → Users.UserId |
| 11 | CreatedAt | DATETIME2 | Default |
| 12 | UpdatedAt | DATETIME2 | NULL |

### 16. ClientPayments

| Sr. No. | Column Name | Datatype (Size) | Constraint |
|---|---|---|---|
| 1 | ClientPaymentId | INT | PK, Identity |
| 2 | InvoiceId | INT | FK → Invoices.InvoiceId |
| 3 | PaymentDate | DATE | NOT NULL |
| 4 | Amount | DECIMAL(12,2) | NOT NULL |
| 5 | PaymentMode | NVARCHAR(20) | CHECK (Cash / UPI / Bank / Cheque) |
| 6 | ReferenceNo | NVARCHAR(50) | NULL |
| 7 | Notes | NVARCHAR(255) | NULL |
| 8 | CreatedAt | DATETIME2 | Default |
