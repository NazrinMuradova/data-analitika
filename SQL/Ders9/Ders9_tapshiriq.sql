--DERS 9 tapshiriq(Subqueries)--

use RetailSalesTrainingDB
select * from Production.Products --cedvelin daxilinde olan melumatlari gorub novbeti addimlari daha duzgun yerine yetirmek ucun istifade etdim
--1-ci tapshiriq:Məhsulların orta qiymətindən yüksək qiymətli məhsulları tapmaq--
select productname, unitprice from Production.Products
where unitprice > (select AVG(unitprice) from Production.Products) --self contained subquery: daxili sorgu xarici sorgudan asılı deyil

--2-ci tapshiriq:Hər müştərinin sifariş etdiyi məhsullardan ən az birinin qiyməti 50-dən yüksək (where 50 < any( subquery)) olub-olmadığını yoxlamaq.
select c.companyname, o.orderid from Sales.Customers as c
JOIN Sales.Orders as o
    on c.custid = o.custid
where 50 < ANY ( select p.unitprice from Sales.OrderDetails as od
JOIN Production.Products as p
    on od.productid = p.productid
where od.orderid = o.orderid )  --Subquery bir nece deyer qaytarır, etdiyimiz muqayise bu siyahıdakı en azı bir deyer ucun dogru olarsa, shert odenir

--3-cu tapshiriq: Bütün digər məhsullardan ucuz məhsulları tapmaq
select p1.productname, p1.unitprice from Production.Products as p1
where p1.unitprice < ALL ( select p2.unitprice from Production.Products as p2 
where p2.productid <> p1.productid ) --ALL subquerynin qaytardıgı butun deyerler ucun dogru olmasını teleb edir

--4-cu tapshiriq:Hər müştərinin son sifariş tarixini tapmaq
select c.companyname, o.orderid, o.orderdate from Sales.Customers as c
JOIN Sales.Orders as o on c.custid = o.custid
where o.orderdate = ( select MAX(o2.orderdate) from Sales.Orders as o2
where o2.custid = o.custid ) --Daxili sorgu xarici sorgunun her setri ucun ayrıca ishleyir ve xarici sorgudakı deyere custid`ye istinad edir

--5-ci tapshiriq:Hansı məhsullar heç bir sifarişdə istifadə olunmayıb
select p.productname from Production.Products as p
where NOT EXISTS (select 1 from Sales.OrderDetails as od
where od.productid = p.productid) --neticeye esasen sifarishde olmayan mehsul olmadi
