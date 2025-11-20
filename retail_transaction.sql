CREATE DATABASE retail_transaction;

use retail_transaction;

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

LOAD DATA LOCAL INFILE 'C:/Users/Admin/Downloads/business case study final exam/retail_transactions.csv'
INTO TABLE retail_transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SHOW tables;

select * from retail_transactions;

--question 1 Total sales amount per region for the last quarter.

SELECT Region, SUM(TotalAmount) AS Sales_Amount FROM retail_transactions WHERE Date BETWEEN '2024-03-01' AND '2024-05-31' GROUP BY Region;

-- question 2 Top 5 best-selling products (by revenue).

SELECT ProductName, SUM(TotalAmount) as revenue FROM retail_transactions GROUP BY ProductName ORDER BY revenue DESC LIMIT 5;

-- question 3 Monthly sales trend across all regions.

SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, Region, SUM(TotalAmount) AS Total_Sales FROM retail_transactions GROUP BY Month, Region ORDER BY Month, Region;

-- question 4 Region-wise contribution to total sales (as a %).

SELECT Region, SUM(TotalAmount) AS Region_Sales, ROUND( (SUM(TotalAmount) / (SELECT SUM(TotalAmount) FROM retail_transactions)) * 100, 2 ) AS Percentage_Contribution FROM retail_transactions GROUP BY Region;

-- question 5 Compare Online vs Offline sales across all months.

SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, PaymentMode, SUM(TotalAmount) AS Total_Sales FROM retail_transactions GROUP BY Month, PaymentMode ORDER BY Month, PaymentMode;

--question 6 Sales trend by Category - Which categories are rising/falling?

SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, Category, SUM(TotalAmount) AS Revenue FROM retail_transactions GROUP BY Month, Category ORDER BY Month, Category;

-- question 7 List customers who purchased more than 10 times.

SELECT CustomerID, Quantity, ProductName FROM retail_transactions WHERE Quantity > 7 ORDER BY Quantity DESC;

