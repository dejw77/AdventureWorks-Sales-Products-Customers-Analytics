CREATE OR ALTER VIEW Sales.v_FactSales AS
SELECT 
    sod.SalesOrderID,
    sod.SalesOrderDetailID,
    CAST(soh.OrderDate AS DATE) AS OrderDate,
    CAST(soh.ShipDate AS DATE) AS ShipDate,
    soh.CustomerID,
    sod.ProductID,
    soh.TerritoryID,
    soh.OnlineOrderFlag, -- 1 = zamówienie online, 0 = przez handlowca
    sod.OrderQty,
    sod.UnitPrice,
    sod.UnitPriceDiscount,
    sod.LineTotal AS SalesAmount, -- Przychód netto dla danej pozycji
    (sod.OrderQty * p.StandardCost) AS TotalCost -- Koszt własny sprzedaży
FROM Sales.SalesOrderDetail sod
INNER JOIN Sales.SalesOrderHeader soh 
    ON sod.SalesOrderID = soh.SalesOrderID
INNER JOIN Production.Product p 
    ON sod.ProductID = p.ProductID
WHERE soh.Status = 5; -- Filtrujemy tylko zrealizowane zamówienia (Shipped)
GO
CREATE OR ALTER VIEW Production.v_DimProduct AS
SELECT 
    p.ProductID,
    p.Name AS ProductName,
    p.ProductNumber,
    ISNULL(p.Color, 'No Color') AS Color,
    p.StandardCost,
    p.ListPrice,
    COALESCE(ps.Name, 'Uncategorized') AS SubcategoryName,
    COALESCE(pc.Name, 'Uncategorized') AS CategoryName
FROM Production.Product p
LEFT JOIN Production.ProductSubcategory ps 
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory pc 
    ON ps.ProductCategoryID = pc.ProductCategoryID;
GO
CREATE OR ALTER VIEW Sales.v_DimCustomer AS
SELECT 
    c.CustomerID,
    c.AccountNumber,
    CASE 
        WHEN c.PersonID IS NOT NULL THEN 'B2C (Individual)'
        WHEN c.StoreID IS NOT NULL THEN 'B2B (Store)'
        ELSE 'Other'
    END AS CustomerType,
    COALESCE(p.FirstName + ' ' + p.LastName, s.Name, 'Unknown') AS CustomerName
FROM Sales.Customer c
LEFT JOIN Person.Person p 
    ON c.PersonID = p.BusinessEntityID
LEFT JOIN Sales.Store s 
    ON c.StoreID = s.BusinessEntityID;
GO
CREATE OR ALTER VIEW Sales.v_DimTerritory AS
SELECT 
    TerritoryID,
    Name AS TerritoryName,
    CountryRegionCode,
    [Group] AS RegionGroup
FROM Sales.SalesTerritory;
GO
