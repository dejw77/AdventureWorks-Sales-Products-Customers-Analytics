USE AdventureWorks2025;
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
    COALESCE(p.FirstName + ' ' + p.LastName, s.Name, 'Unknown') AS CustomerName,
    COALESCE(st.Name, 'Unknown') AS CustomerTerritory,
    COALESCE(cr.Name, 'Unknown') AS CustomerCountry,
    COALESCE(st.[Group], 'Unknown') AS CustomerRegionGroup
FROM Sales.Customer c
LEFT JOIN Person.Person p 
    ON c.PersonID = p.BusinessEntityID
LEFT JOIN Sales.Store s 
    ON c.StoreID = s.BusinessEntityID
LEFT JOIN Sales.SalesTerritory st 
    ON c.TerritoryID = st.TerritoryID
LEFT JOIN Person.CountryRegion cr 
    ON st.CountryRegionCode = cr.CountryRegionCode;
GO
