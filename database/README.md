# Northwind Database Analysis

**Course:** CAP2761C — Database Analysis  
**Project:** Sales, Customer and Product Performance  
**Team:** \[Justin Blanco, \[Jean Saus\]&nbsp;  
**Repository:** \[[https\://github.com/tssjbs/Northwind-Business-Performance-Analysis](https://github.com/tssjbs/Northwind-Business-Performance-Analysis) \]

## Project overview

This project uses the Northwind sample database to analyze the operations of a fictional trading company. Using T-SQL in Azure SQL Database, we investigate sales trends, customer purchasing behavior, product performance and shipping efficiency. The goal is to translate relational data into actionable business insights and demonstrate database analysis techniques.

## Objectives

- Identify monthly sales trends and the strongest sales periods.  
- Identify high-value and frequent customers and measure customer concentration.  
- Evaluate product and category sales and identify potential inventory replenishment priorities.  
- Compare shipping performance across carriers.  
- Demonstrate joins, aggregation, subqueries, common table expressions (CTEs), window functions, a stored procedure and a reusable view.

## Technology

| Tool | Purpose |
| :---- | :---- |
| Azure SQL Database | Database hosting and query testing |
| T-SQL | Data retrieval, aggregation and database objects |
| Visual Studio Code with SQL Server extension | Required final query execution and development environment (verification pending) |
| Microsoft Excel | Four editable data visualizations |
| GitHub | Source control, documentation and collaboration |

## Database structure

The database is named `Northwind`, with eight tables in the `dbo` schema. The analysis covers order dates from July 1996 through May 1998\.

| Table | Records | Purpose |
| :---- | ----: | :---- |
| Category | 8 | Product classifications |
| Customer | 91 | Customer information |
| Employee | 9 | Employees and reporting relationships |
| OrderDetails | 2,155 | Order line items, prices, quantities and discounts |
| Product | 77 | Products and inventory |
| SalesOrder | 830 | Order headers and shipping information |
| Shipper | 3 | Shipping companies |
| Supplier | 29 | Product suppliers |

The principal relationships connect customers, employees and shippers to sales orders; sales orders and products to order details; and categories and suppliers to products. Employees also have a self-referencing reporting relationship. Primary and foreign key checks were performed in Azure, and `DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS` returned no violations.

## Analytical methodology

- **Gross sales:** unit price × quantity.  
- **Discount amount:** gross sales × discount rate.  
- **Net sales:** gross sales less discounts.  
- **Order count:** distinct order IDs, not order line counts.  
- **Average order value:** net sales divided by distinct orders.  
- **Shipping days:** difference between order date and shipped date.  
- **Late shipment:** shipped date after required date.  
- **Freight analysis:** aggregate order-level freight once per order to avoid duplication across line items.

Net sales are not profit: reliable product cost data are not available. Monetary values are rounded for reporting, so independently aggregated totals may differ by a few cents.

## SQL query catalog

| Query | Business question | Main techniques |
| :---- | :---- | :---- |
| 01 | How do monthly sales change over time? | Joins, GROUP BY, SUM, COUNT DISTINCT |
| 02 | Which months generate the highest net sales? | CTE, RANK |
| 03 | How does net sales growth change month to month? | CTE, LAG, CASE |
| 04 | Which carriers perform best on shipping delays and freight ratios? | Joins, CTE, DATEDIFF, CASE |
| 05 | Which ten customers generate the most net sales? | Joins, TOP, aggregation |
| 06 | Which customers placed at least 15 orders? | GROUP BY, HAVING |
| 07 | Which customers generate above-average net sales? | CTE, subquery |
| 08 | How much does each customer contribute to total net sales? | CTE, ranking, running totals |
| 09 | Which ten products generate the most net sales? | Joins, TOP, aggregation |
| 10 | Which product categories contribute the most sales? | Joins, CTE, ranking |
| 11 | What are the top three products in each category? | DENSE\_RANK, PARTITION BY |
| 12 | Which products warrant inventory replenishment review? | CTE, joins, CASE, COALESCE, NTILE |

## Stored procedure and view

### `dbo.usp_CustomerPerformance`

Accepts a customer ID and returns customer performance information if the customer exists. An IF/ELSE condition returns a customer-not-found message otherwise. Both branches were tested in Azure.

```sql
EXEC dbo.usp_CustomerPerformance @CustomerID = 'QUICK';
EXEC dbo.usp_CustomerPerformance @CustomerID = 'ZZZZZ';
```

### `dbo.vw_SalesPerformance`

Provides a reusable order-line dataset combining sales, customers, employees, products, categories and shippers. It includes calculated sales amounts and shipping status. The view was validated against 2,155 order lines and 830 distinct orders. Freight is excluded from this line-level view to avoid double counting.

```sql
SELECT TOP (10) * FROM dbo.vw_SalesPerformance;
SELECT COUNT(*) AS RecordCount FROM dbo.vw_SalesPerformance;
```

## Executive findings

| Metric | Result |
| :---- | ----: |
| Total net sales (category aggregation) | \$1,265,793.06 |
| Total orders | 830 |
| Units sold | 51,317 |
| Customers with orders | 89 |
| Highest sales month | April 1998 |
| Highest-value customer | QUICK-Stop |
| Highest-sales product | Côte de Blaye |
| Leading category | Beverages |

The category aggregation is used as the reporting total here. Customer aggregation gives \$1,265,793.08; the \$0.02 difference reflects rounding.

## Data visualizations

All four visualizations use actual Azure SQL query exports. Editable Excel workbooks accompany the PNG charts.

### 1\. Monthly net sales trends — Query 01

![Monthly net sales line chart](visualizations/01_Monthly_Net_Sales.png)

[Excel workbook](http://visualizations/01_Monthly_Net_Sales.xlsx)

Net sales generally increased over the reporting period, reaching \$123,798.68 in April 1998\. May 1998 recorded \$18,333.63, but the month may be incomplete; its decline should not be interpreted as a full-month comparison without checking the final order date.

### 2\. Top 10 customers by net sales — Query 05

![Top ten customers bar chart](visualizations/02_Top_10_Customers.png)

[Excel workbook](http://visualizations/02_Top_10_Customers.xlsx)

QUICK-Stop leads with $110,277.31,followedbyErnstHandel($104,874.98) and Save-a-lot Markets (\$104,361.95). Together these three customers account for \$319,514.24, approximately 25.24% of company net sales. The top ten account for \$570,145.06 (45.04%). This indicates a meaningful concentration of revenue among major customers.

### 3\. Top 10 products by net sales — Query 09

![Top ten products bar chart](visualizations/03_Top_10_Products.png)

[Excel workbook](http://visualizations/03_Top_10_Products.xlsx)

Côte de Blaye leads with $141,396.74,approximately11.17%oftotalnetsales.ThüringerRostbratwurst($80,368.67) and Raclette Courdavault (\$71,155.70) follow. The top ten products generate \$558,961.17 (44.16%).

### 4\. Product category contribution — Query 10

![Product category contribution doughnut chart](visualizations/04_Category_Contribution.png)

[Excel workbook](http://visualizations/04_Category_Contribution.xlsx)

| Category | Net sales |
| :---- | ----: |
| Beverages | \$267,868.18 |
| Dairy Products | \$234,507.29 |
| Confections | \$167,357.23 |
| Meat/Poultry | \$163,022.36 |
| Seafood | \$131,261.74 |
| Condiments | \$106,047.09 |
| Produce | \$99,984.58 |
| Grains/Cereals | \$95,744.59 |

Beverages and Dairy Products together generate \$502,375.47, approximately 39.69% of total net sales.

## Business recommendations

1. Use monthly sales trends to support demand forecasting, comparing complete reporting periods.  
2. Prioritize retention of major customers while expanding the customer base to reduce revenue concentration.  
3. Monitor stock levels and supplier reliability for leading products and categories; consider lead times and demand before changing reorder levels.  
4. Review shipping delays and freight ratios together before selecting carriers or renegotiating shipping terms.  
5. Investigate opportunities in lower-sales categories without assuming that low revenue means low profitability.

## Proposed repository structure

```
Northwind-Sales-Analysis/
├── README.md
├── sql/
│   ├── Northwind_Azure_VSCode.sql
│   ├── Northwind_Verify.sql
│   ├── 01_Sales_Analysis.sql
│   ├── 02_Customer_Analysis.sql
│   ├── 03_Product_Analysis.sql
│   ├── 04_Stored_Procedure.sql
│   └── 05_Sales_View.sql
├── visualizations/
│   ├── 01_Monthly_Net_Sales.xlsx
│   ├── 01_Monthly_Net_Sales.png
│   ├── 02_Top_10_Customers.xlsx
│   ├── 02_Top_10_Customers.png
│   ├── 03_Top_10_Products.xlsx
│   ├── 03_Top_10_Products.png
│   ├── 04_Category_Contribution.xlsx
│   └── 04_Category_Contribution.png
├── screenshots/
└── presentation/
    └── Northwind_Presentation.pptx
```

This is the intended layout; SQL analysis filenames and presentation must be matched to the final committed files.

## How to run the project

1. Clone or download the repository.  
2. Install Visual Studio Code and the SQL Server (mssql) extension.  
3. Connect to an authorized Azure SQL instance using the `Northwind` database. Do not commit credentials or connection secrets.  
4. For a new, empty Northwind database only, run `sql/Northwind_Azure_VSCode.sql` to install the schema and sample data. Do not reinstall over the existing project database.  
5. Run `sql/Northwind_Verify.sql` and confirm the expected record counts and integrity checks.  
6. Run the sales, customer and product analysis scripts individually and inspect the results.  
7. Create and test the stored procedure and view using their scripts.  
8. Open the four Excel workbooks to review the data and charts.

## Team contributions

Complete this section using actual work and GitHub commit history before submission.

| Team member | Actual contributions | GitHub username |
| :---- | :---- | :---- |
| \[Student 1 / team leader\] | \[Describe completed work\] | \[Username\] |
| \[Student 2\] | \[Describe completed work\] | \[Username\] |
| \[Student 3\] | \[Describe completed work\] | \[Username\] |

Each team member should contribute their own work through commits or pull requests. Query comments should identify the actual author and business purpose.

## Project status

- [x] Azure database installation and integrity checks  
- [x] Twelve analytical queries tested in Azure SQL Query Editor  
- [x] Stored procedure and both IF/ELSE branches tested in Azure  
- [x] Sales performance view created and validated in Azure  
- [x] Four Excel visualizations and PNG exports created  
- [ ] Verify all required queries in VS Code  
- [ ] Create repository and invite collaborators  
- [ ] Commit SQL scripts, documentation and visualizations  
- [ ] Verify chart rendering in Excel and README image links on GitHub  
- [ ] Confirm team contributions and author names  
- [ ] Complete presentation, rehearsal and final submission

## References

- Microsoft Northwind sample database: [https\://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs)  
- Microsoft T-SQL documentation: [https\://learn.microsoft.com/en-us/sql/t-sql/language-reference](https://learn.microsoft.com/en-us/sql/t-sql/language-reference)  
- Azure SQL Database documentation: [https\://learn.microsoft.com/en-us/azure/azure-sql/database/](https://learn.microsoft.com/en-us/azure/azure-sql/database/)  
- SQL Server extension for VS Code: [https\://marketplace.visualstudio.com/items?itemName=ms-mssql.mssql](https://marketplace.visualstudio.com/items?itemName=ms-mssql.mssql)  
- Project data source: the supplied Northwind SQL script adapted for Azure SQL and the team's exported query results.

Generative AI assisted with development plan , visualization and  preparation. The team is responsible for SQL  development implementation and  execution, verifying results, understanding the queries and accurately reporting individual contributions.