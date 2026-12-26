# AdventureWorks Sales & Customer Analytics (SQL & Power BI)

##  Project Overview
An end-to-end Business Intelligence project analyzing sales performance, product profitability, and customer segmentation using the **AdventureWorks2025** transactional database (OLTP). 

The primary goal was to transform raw, normalized tables into a clean **Star Schema** data model using **T-SQL views**, and build an interactive, multi-page **Power BI** report to uncover actionable business insights.

---

##  Tech Stack & Skills
* **Database & ETL:** Microsoft SQL Server (SSMS), T-SQL (Views, Joins, `CASE` logic, `COALESCE`, data cleaning & filtering)
* **Data Modeling:** Star Schema (1 Fact table, 4 Dimension tables including a dedicated DAX Date table)
* **Data Analysis & Visualization:** Power BI Desktop, DAX (Measures, Calculated Columns, `DIVIDE`, `CALCULATE`, `DISTINCTCOUNT`), Conditional Formatting, Interactive Slicers & Page Navigation

---

## Data Architecture (Star Schema)
Instead of importing raw OLTP tables directly into Power BI, a dedicated analytical layer was built in SQL Server using views:

* **`Sales.v_FactSales`** – Transaction-level sales details (`SalesOrderDetail` + `SalesOrderHeader` + `Product`), filtered for completed orders (`Status = 5`), including calculated `TotalCost` and `SalesAmount`.
* **`Production.v_DimProduct`** – Flattened product hierarchy (`Product` -> `Subcategory` -> `Category`) with `COALESCE` handling for uncategorized items.
* **`Sales.v_DimCustomer`** – Customer dimension enriched with geographic attributes (`Country`, `Territory`, `RegionGroup`) and segmented into **B2B (Store)** vs. **B2C (Individual)**.
* **`Sales.v_DimTerritory`** – Sales regions and country mappings.
* **`DimDate`** – Dynamic calendar table created in DAX using `CALENDARAUTO()`.

---

## 📊 Dashboard Preview

### 1. Sales Overview
*Tracks overall revenue, costs, order volume, average order value, sales channels (Reseller vs. Online), monthly trends, and geographic distribution.*
![Sales Dashboard](images/01_sales.overview.jpg)

### 2. Product Performance & Profitability
*Analyzes category breakdowns, top-selling products, and a Profitability Matrix comparing revenue against profit margin across subcategories.*
![Products Dashboard](images/02_products_performance.jpg)

### 3. Customer Analytics
*Explores B2B vs. B2C segmentation, customer retention (Repeat Customer Rate), geographic distribution, and Top 10 corporate accounts with conditional profit formatting.*
![Customers Dashboard](images/03_customers_analytics.jpg)

---

## 🧮 Key DAX Measures

Total Sales = SUM('Sales v_FactSales'[SalesAmount])

Gross Profit = [Total Sales] - [Total Cost]

Profit Margin % = DIVIDE([Gross Profit], [Total Sales], 0)

Average Order Value = DIVIDE([Total Sales], [Total Orders], 0)

Repeat Customer Rate % = 
VAR RepeatCustomers = 
    COUNTROWS(
        FILTER(
            VALUES('Sales v_FactSales'[CustomerID]),
            [Total Orders] > 1
        )
    )
RETURN
DIVIDE(RepeatCustomers, [Active Customers], 0)

---

##  Key Business Insights
1. **Sales Channel Dominance:** The Reseller (B2B) channel generates the majority of total revenue (**~\$80M**) compared to the Online channel (**~\$29M**), highlighting the company's reliance on wholesale partnerships.
2. **May 2023 Profitability Drop & Seasonality:** While overall revenue shows a strong upward trend between 2022 and 2025 (peaking at over **\$5M/month** in late 2024 and spring 2025), a sharp dip occurred in **May 2023**, where both sales dropped and **Gross Profit plunged below zero** due to heavy promotional discounting and high product costs. *(Note: The sharp drop in June 2025 reflects a partial final month in the dataset).*
3. **Volume vs. Margin Trade-off:** **Bikes** drive over 85% of total revenue with lower margins (~6%–14%), whereas **Accessories** like *Helmets* (~47% margin) and *Shorts* (~38% margin) deliver the highest profitability per unit.
4. **Loss-Making Accounts & Subcategories:** Certain clothing lines (e.g., *Jerseys*) and top-revenue B2B store accounts operate at a negative gross profit margin due to excessive discounting.
5. **Pareto Principle in Customer Base:** Individual buyers (**B2C**) account for over **96%** of the active customer base, while corporate stores (**B2B**) represent less than **4%** of customers but drive the vast majority of revenue.

---

## Repository Structure

├── images/                       # Dashboard screenshots
├── sql/                          # T-SQL scripts for creating analytical views
├── AdventureWorks Analytics.pbix # Power BI Desktop report file
└── README.md                     # Project documentation
```
