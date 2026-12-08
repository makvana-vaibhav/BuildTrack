-- Fixed data the app needs before anyone can log in.
INSERT INTO dbo.RoleMaster (RoleName) VALUES ('Owner');
INSERT INTO dbo.RoleMaster (RoleName) VALUES ('Supervisor');
INSERT INTO dbo.RoleMaster (RoleName) VALUES ('Driver');

INSERT INTO dbo.VehicleTypeMaster (TypeName, BillingUnit) VALUES ('Truck', 'Trip');
INSERT INTO dbo.VehicleTypeMaster (TypeName, BillingUnit) VALUES ('Tractor', 'Trip');
INSERT INTO dbo.VehicleTypeMaster (TypeName, BillingUnit) VALUES ('JCB', 'Hour');
INSERT INTO dbo.VehicleTypeMaster (TypeName, BillingUnit) VALUES ('Roller', 'Hour');

INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Diesel');
INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Repair');
INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Spare Parts');
INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Tyres');
INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Material');
INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Transport');
INSERT INTO dbo.ExpenseCategoryMaster (CategoryName) VALUES ('Other');
