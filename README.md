# Retail Transactions Analysis — README

## Project Overview

This repository contains SQL scripts and instructions used to analyze the retail transaction dataset and to build a simple sales dashboard. The analysis answers the following business questions for Q3-support and general sales strategy:

1. Total sales amount per region for the last quarter.
2. Top 5 best-selling products (by revenue).
3. Monthly sales trend across all regions.
4. Region-wise contribution to total sales (as a %).
5. Compare Online vs Offline sales across all months.
6. Sales trend by Category — identify rising/falling categories.
7. List customers who purchased more than 10 times.

## Files

* `retail_transactions.csv` — Source CSV with transaction data. (Path used during this project: `/mnt/data/retail_transactions_updated.csv`)
* `README.md` — This file.
* SQL commands are shown below in the **SQL** section.

> **Note:** The CSV file path used in the import examples above is the local file path. When connecting tools (Power BI / Excel) or moving files, update paths to match your machine.

---

## Environment & Assumptions

* Database: **MySQL** (8.x recommended)
* Date format: `YYYY-MM-DD` in the CSV
* Numeric types store monetary values in `DECIMAL` for accuracy
* The provided SQL uses MySQL functions (e.g., `DATE_FORMAT`). For PostgreSQL or SQLite, minor syntax adjustments are required.

---

## Create Database & Table

```sql
CREATE DATABASE retail_transaction;
USE retail_transaction;

CREATE TABLE retail_transactions (
  TransactionID INT PRIMARY KEY,
  Date DATE,
  ProductName VARCHAR(255),
  Category VARCHAR(100),
  Region VARCHAR(50),
  SalesChannel VARCHAR(20),
  Quantity INT,
  UnitPrice DECIMAL(10,2),
  TotalAmount DECIMAL(12,2),
  PaymentMode VARCHAR(50),
  CustomerID INT
);
```

## Import CSV into MySQL (example CLI)

**Important:** Adjust the file path to match where your CSV is stored. Example used in this project:

```
LOAD DATA LOCAL INFILE '/mnt/data/retail_transactions_updated.csv'
INTO TABLE retail_transactions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
```

If you are using Windows paths, use forward slashes (`C:/path/to/file.csv`) or escape backslashes.

---

## SQL Queries (Answers to project questions)

### 1) Total sales amount per region for the last quarter

> Replace the date window with the last 3 months available in your dataset if necessary.

```sql
SELECT Region, SUM(TotalAmount) AS Sales_Amount
FROM retail_transactions
WHERE Date BETWEEN '2024-03-01' AND '2024-05-31'
GROUP BY Region;
```

### 2) Top 5 best-selling products (by revenue)

```sql
SELECT ProductName, SUM(TotalAmount) AS revenue
FROM retail_transactions
GROUP BY ProductName
ORDER BY revenue DESC
LIMIT 5;
```

### 3) Monthly sales trend across all regions (monthly totals)

```sql
SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, SUM(TotalAmount) AS Total_Sales
FROM retail_transactions
GROUP BY Month
ORDER BY Month;
```

If you want the breakdown for each region per month:

```sql
SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, Region, SUM(TotalAmount) AS Total_Sales
FROM retail_transactions
GROUP BY Month, Region
ORDER BY Month, Region;
```

### 4) Region-wise contribution to total sales (as a %)

```sql
SELECT Region,
       SUM(TotalAmount) AS Region_Sales,
       ROUND((SUM(TotalAmount) / (SELECT SUM(TotalAmount) FROM retail_transactions)) * 100, 2) AS Percentage_Contribution
FROM retail_transactions
GROUP BY Region;
```

### 5) Compare Online vs Offline sales across all months

(Using `PaymentMode` for channel as in your current table; if you want to use `SalesChannel`, swap the column.)

```sql
SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, PaymentMode AS Channel, SUM(TotalAmount) AS Total_Sales
FROM retail_transactions
GROUP BY Month, Channel
ORDER BY Month, Channel;
```

### 6) Sales trend by Category

Simple monthly revenue per category (easy to visualize in Excel/Power BI):

```sql
SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, Category, SUM(TotalAmount) AS Revenue
FROM retail_transactions
GROUP BY Month, Category
ORDER BY Month, Category;
```

> Tip: Export this table and create a clustered column chart (Month on X, Revenue on Y, Category as series) to spot rising/falling categories.

### 7) List customers who purchased more than 10 times

If you need customers with > 10 transactions:

```sql
SELECT CustomerID, COUNT(*) AS txn_count, SUM(TotalAmount) AS total_spend
FROM retail_transactions
GROUP BY CustomerID
HAVING COUNT(*) > 10
ORDER BY txn_count DESC;
```

> The earlier query in the script (`SELECT CustomerID, Quantity, ProductName FROM retail_transactions WHERE Quantity > 7 ORDER BY Quantity DESC;`) finds single transactions with high quantity; the query above finds frequent customers.

---

## Dashboard (visualization guide)

### Files: use the saved SQL outputs or connect Power BI / Excel directly to the `retail_transactions` table.

### Suggested visuals (simple & effective):

* **Sales by Region** — Pie or Donut (or horizontal bar)
* **Sales by Month** — Line chart (overall monthly trend)
* **Top 5 Products** — Vertical bar chart
* **Category Performance Trend** — Clustered column chart (Month vs Category)
* **Sales Channel Distribution** — Horizontal bar chart or KPI cards
* **KPI cards** — Total Sales, Total Transactions, Distinct Customers, Average Transaction Value

### Layout tip

Place KPI cards at top, trend charts center, breakdown charts (top products, channels) at left/right.
