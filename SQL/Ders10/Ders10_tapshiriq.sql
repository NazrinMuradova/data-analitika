create database BusinessCasesDB
Go
use BusinessCasesDB;
go

--Case 2,3,4,7,12 ucun cedvel-
CREATE TABLE Employees
(
   EmployeeID INT PRIMARY KEY,
   FirstName VARCHAR(50),
   LastName VARCHAR(50),
   City VARCHAR(50),
   Department VARCHAR(50),
   Title VARCHAR(50),
   Salary INT,
   HireDate DATE
)
--Sample Data
INSERT INTO Employees VALUES
(1,'Ali','Mammadov','Baku','IT','Developer',4500,'2021-02-10'),
(2,'Nigar','Aliyeva','Baku','HR','HR Specialist',3500,'2022-03-15'),
(3,'John','Smith','London','IT','Data Analyst',7000,'2020-06-20'),
(4,'Anna','Brown','Baku','Sales','Sales Manager',5500,'2019-08-12'),
(5,'Sara','Ali','Dubai','Sales','Sales Executive',3000,'2023-01-01'),
(6,'Elvin','Huseynov','Baku','IT','Senior Developer',8000,'2018-05-05')

--Case 1,8,10 ucun cedvel--
CREATE TABLE Orders
(
   OrderID INT PRIMARY KEY,
   CustomerID INT,
   OrderDate DATE,
   TotalAmount DECIMAL(10,2)
)
INSERT INTO Orders VALUES
(1,1,'2023-01-10',12000),
(2,2,'2023-02-11',30000),
(3,3,'2023-03-05',15000),
(4,1,'2023-04-01',25000),
(5,4,'2023-05-12',7000),
(6,2,'2023-06-15',20000)

--Case 11 ucun cedvel--
CREATE TABLE Customers
(
   CustomerID INT PRIMARY KEY,
   CustomerName VARCHAR(100),
   Phone VARCHAR(20),
   City VARCHAR(50)
)
INSERT INTO Customers VALUES
(1,'ABC Company','0501112233','Baku'),
(2,'Global Tech','0502223344','London'),
(3,'Smart Solutions','0503334455','Dubai'),
(4,'Future Systems','0504445566','Baku')

--Case 5 ucun cedvel--
CREATE TABLE TestUsers
( UserID INT,
  UserName VARCHAR(50) )

--Case 6 ucun cedvel--
CREATE TABLE EmpInfo
(
   EmployeeID INT,
   Name VARCHAR(50),
   Title VARCHAR(50),
   Salary INT,
   ExperienceMonths INT,
   EmpInformation VARCHAR(1000)
)
INSERT INTO EmpInfo VALUES
(1,'Ali','Developer',3000,2,NULL),
(2,'Nigar','Analyst',3500,8,NULL),
(3,'John','Developer',4000,13,NULL),
(4,'Anna','Manager',5000,20,NULL),
(5,'Sara','Lead',6000,30,NULL)

--Case 13 ucun cedvel--
CREATE TABLE Accounts
(
   AccountID INT PRIMARY KEY,
   CustomerName VARCHAR(100),
   Balance DECIMAL(10,2)
)
INSERT INTO Accounts VALUES
(1,'Ali Mammadov',5000),
(2,'Nigar Aliyeva',3000),
(3,'John Smith',10000)

--CASE 1: Bonus hesablanmasi--
select TotalAmount from Orders

declare @salesAmount decimal(12,2);
declare @bonus decimal(12,2);

select @salesAmount = SUM(TotalAmount) from Orders

if @salesAmount > 50000
set @bonus = @salesAmount * 0.20;
else
set @bonus = @salesAmount * 0.10;
select @salesAmount as SalesAmount, @bonus as BonusAmount
print 'Satish: ' + cast(@salesAmount as varchar(20))
print 'Bonus: ' + cast(@bonus as varchar(20))
go
--CASE2: Maash statusu--
--1-ci usul
select Salary, iif(Salary>6000, 'High Salary', 'Normal Salary') as SalaryStatus --iif icerisinde verdiyimiz shert dogrudursa shertden sonraki ifade cap olunur, eks halda novbeti ifade print olunur
from Employees
--2-ci usul
select Salary, 
case when Salary>6000 then 'High Salary'
else 'Normal Salary'
end as SalaryStatus from Employees
go
--CASE3: Ishe erken bashlayan ishci--
declare @firstEmployee varchar(50)
select top 1 @firstEmployee = FirstName
from Employees
order by HireDate asc
select @firstEmployee as FirstEmployee
go
--CASE4:Maash artitilmasi--
declare @employeeCount int;
select @employeeCount = count(*) from Employees
if @employeeCount > 5 --Tapshiriq shertinde yazilan say bizim cedveldeki isci sayindan cox cox boyuk oldugundan sayi deyishdim
update Employees set salary = salary * 1.15 -- ishci sayi 100den cox olarsa maashlara 15% artim olur
else 
update Employees set salary = salary * 1.07 
select * from Employees
go   -- bu kodu her defe execute etdikde tapshiriq evvelki run olunmush veziyyetindeki neticeden davam edir, original veziyyetinden yox. Sebeb her defe update ishlenmesidir
--CASE5:Avtomatik ID generatoru
delete from TestUsers --evvelceden delete istifade edirem ki tekrar ishletsem dublikat olmasin
declare @i int = 1
while @i <= 10

begin
insert into TestUsers(UserID, UserName)
values(@i, 'TestUser' + CAST(@i as varchar(10)))
set @i = @i +1
end;

select * from TestUsers
go
--CASE6:experience analizi
declare @id int = 1; --hazirda yoxlanilan ishcinin id'si
declare @MaxID int;--son ishcinin id'si
select @MaxID = MAX(EmployeeID) from EmpInfo --en boyuk empid tapilir

--ishcileri yoxlayir novbeyle
while @id <= @MaxID
begin
--tecrube ayina esasen status teyin edilir
 if (select ExperienceMonths from EmpInfo where EmployeeID = @id) < 6
 update EmpInfo set EmpInformation = 'Junior' where EmployeeID = @id;
 else if (select ExperienceMonths from EmpInfo where EmployeeID = @id) <= 18
 update EmpInfo set EmpInformation = 'Middle' where EmployeeID = @id;
 else 
 update EmpInfo set EmpInformation = 'Senior' where EmployeeID = @id;
 set @id = @id + 1; --novbeti ishciye kecir
 end;
 go
 --select * from EmpInfo 
 
 --CASE7:Bakı şəhərində işləyən işçilərin view
 create view vw_BakuEmployees as
 select
    EmployeeID as empid,
    FirstName as firstname,
    LastName as lastname,
    City as city,
    Title as title
from Employees
where City = 'Baku';
go
--View'dan melumatları elde edirik
select * from vw_BakuEmployees;

--CASE8:Top satish view
create view vw_TopOrders as
select top 10
OrderID, CustomerID, OrderDate, TotalAmount from Orders
order by TotalAmount desc;
go
select * from vw_TopOrders;

--CASE9:Bonus hesabi
create function dbo.CalculateBonus (@salary INT) --function yaradilir
returns decimal(10,2) as 
begin
declare @bonus decimal(10,2);
--Maasha esasen bonus hesablayir
if @salary > 5000
set @bonus = @salary * 0.20;
else
set @bonus = @salary * 0.10;
return @bonus; --Hesablanan bonus qaytarilir
end;
go
select dbo.CalculateBonus(7000) as BonusAmount;

--CASE10:Table valued function
--Table-valued function yarat
create function dbo.GetOrdersByDate (@startdate DATE,@enddate DATE) returns table as
return (
--2.Lazım olan sutunları secirik
select OrderID,CustomerID,OrderDate,TotalAmount from Orders where OrderDate BETWEEN @startdate AND @enddate);
GO
--3.Function-u cagırırıq
select * from dbo.GetOrdersByDate('2023-02-11', '2023-05-31') --random tarix intervali secdim

--CASE11:Müştəri əlavə edən PROCEDURE
create procedure dbo.InsertCustomer
@Name  VARCHAR(100),
@Phone VARCHAR(20),
@City  VARCHAR(50) as 
begin
declare @NewID int;
select @NewID = ISNULL(MAX(CustomerID), 0) + 1 from Customers
insert into Customers (CustomerID, CustomerName, Phone, City)
values (@NewID, @Name, @Phone, @City)
end;
GO
exec InsertCustomer 'Ali', '0501234567', 'Baku';
select * from Customers

--CASE12:Maaş artırma proseduru
create procedure dbo.IncreaseSalaryByDepartment @Department varchar(50) as
begin
declare @percent decimal(5,2)
set @percent = case @Department
when 'IT' then 0.20
when 'HR' then 0.10
when 'Sales' then 0.15
else NULL
end;
if @percent IS NULL
begin
print 'Bilinmeyen department: ' + @Department;
return;
end
update Employees
set Salary = Salary * (1 + @percent)
where Department = @Department
end;
GO
--Her EXEC maashı yeniden artırır
exec IncreaseSalaryByDepartment 'IT';
select EmployeeID, FirstName, Department, Salary from Employees

--CASE13:Bank əməliyyatı (Transaction Procedure)
create procedure dbo.WithdrawMoney @AccountID int, @Amount decimal(10,2) as
begin
set nocount on;
declare @Balance decimal(10,2)
begin try
begin tran;

select @Balance = Balance from Accounts where AccountID = @AccountID;
if @Balance IS NULL
begin
rollback tran;
print 'Hesab tapilmadi. ROLLBACK edildi'
return;
end
if @Balance >= @Amount
begin
update Accounts
set Balance = Balance - @Amount where AccountID = @AccountID;
commit tran;
print 'Emeliyyat ugurlu oldu'
end
else
begin
rollback tran;
print 'Balans kifayet deyil. ROLLBACK edildi'
end
end try
 begin catch
if @@TRANCOUNT > 0
rollback tran;
throw;
end catch
end;
--yoxlayiriq
EXEC WithdrawMoney @AccountID = 2, @Amount = 2000;   -- ugurlu
EXEC WithdrawMoney @AccountID = 1, @Amount = 9999;   --balans kifayet deyil,ROLLBACK edildi

select * from Accounts
