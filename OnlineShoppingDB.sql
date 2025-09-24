-- ================================================
-- Name      : Deepa Ramu
-- StudentID   : @00801743
-- Assignment: ADB -- Assignment2 -- Task 2
-- ================================================

-- Creating Database 
CREATE DATABASE OnlineShoppingDB;

-- Use Database
Use OnlineShoppingDB;

-- Verify imported data in the Customers table
SELECT * FROM Customers;

-- Verify imported data in the Products table
SELECT * FROM Products;

-- Verify imported data in the Orders table
SELECT * FROM Orders;

-- Verify imported data in the Orders_items table
SELECT * FROM Order_items;

-- Verify imported data in the Payments table
SELECT * FROM Payments;

-- Add a foreign key constraint linking Orders to Customers
ALTER TABLE Orders ADD CONSTRAINT fk_customers
  FOREIGN KEY(customer_id) REFERENCES Customers(customer_id)

-- Add a foreign key constraint linking Order_items to Orders
ALTER TABLE Order_items ADD CONSTRAINT fk_orders
  FOREIGN KEY(order_id) REFERENCES Orders(order_id)

-- Add a foreign key constraint linking Order_items to Products
ALTER TABLE Order_items ADD CONSTRAINT fk_products
  FOREIGN KEY(product_id) REFERENCES Products(product_id)

 -- Add a foreign key constraint linking Payments to Orders
ALTER TABLE Payments ADD CONSTRAINT fk_payment_orders
  FOREIGN KEY(order_id) REFERENCES Orders(order_id)

-- ===========================================================================
-- Q2 : Orders with a total amount between £500 and £1000.

SELECT 
	c.name AS Name,
	c.country AS Country,
	SUM(oi.total_amount) AS OrderTotal												-- Total amount spent by the customer
 FROM dbo.Customers c
 INNER JOIN dbo.Orders  o ON c.customer_id = o.customer_id
 INNER JOIN dbo.Order_items oi ON o.order_id = oi.order_id
 GROUP BY c.name, c.country																-- Group by customer name and country
 HAVING SUM(oi.total_amount) BETWEEN 500 AND 1000				-- Filter customers whose total order amount is between 500 and 1000
 ORDER BY OrderTotal DESC																-- Sort by highest to lowest order total

 -- ===============================================================================
 -- Q3 : Get the total amount paid by customers  belonging to UK who bought at least more than three products in an order.

SELECT	
	c.customer_id AS CustomerId,
	c.name AS Name,
	c.country AS Country,
	COUNT(DISTINCT oi.product_id) AS ProductCount,	                        -- Number of distinct products ordered
	SUM(p.Amount_paid) AS TotalAmount                                               -- Total payment made by the customer
FROM dbo.Customers c
INNER JOIN dbo.Orders o ON o.customer_id = c.customer_id
INNER JOIN dbo.Payments p ON p.order_id = o.order_id
INNER JOIN dbo.Order_items oi ON oi.order_id = o.order_id
WHERE c.country = 'UK'																			-- Filter for customers from the UK
GROUP BY c.customer_id, c.country, c.name
HAVING COUNT(DISTINCT oi.product_id) > 3									    -- Only include customers who ordered more than 3 distinct products

-- =======================================================================================
-- Q4 : Write a query that returns the highest and second highest amount_paid from UK or Australia (after applying VAT as 12.2%)

SELECT DISTINCT TOP 2 GrossAmountPaid
FROM (
    SELECT 
        ROUND(p.amount_paid + (p.amount_paid * 0.122), 0) AS GrossAmountPaid,  -- Gross amount after 12.2% addition
        DENSE_RANK() OVER (ORDER BY ROUND(p.amount_paid + (p.amount_paid * 0.122), 0) DESC) AS RankValue  -- Rank by gross amount
    FROM dbo.Payments p
    INNER JOIN dbo.Orders o ON o.order_id = p.order_id
    INNER JOIN dbo.Customers c ON o.customer_id = c.customer_id
    WHERE c.country IN ('UK', 'Australia')  -- Filter customers from UK and Australia
) AS RESULT
WHERE RankValue <= 2  -- Get top 2 gross amounts
ORDER BY GrossAmountPaid DESC

-- ========================================================================================
-- Q5 : Distinct product_name and the total quantity purchased for each product 

SELECT 
    p.product_id AS ProductId,
    p.product_name AS Name,
    SUM(oi.quantity) AS TotalQuantity	-- Total quantity ordered for each product
FROM dbo.Products p
INNER JOIN dbo.Order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY TotalQuantity DESC			-- Sort products by total quantity in descending order

-- ===================================================================================== 
-- Q6 : Update the amount_paid of customers who purchased either laptop or smartphone as products and amount_paid>=170000 at discount of 5%

CREATE PROCEDURE ApplyDiscountForHighValueTechOrders
AS
BEGIN
    UPDATE p
    SET p.amount_paid = p.amount_paid * 0.95											-- Apply 5% discount
    OUTPUT 
        inserted.payment_id,
        inserted.order_id,
        inserted.amount_paid AS NewAmountPaid										-- Show updated payment details
    FROM dbo.Payments p
    INNER JOIN dbo.Orders o ON o.order_id = p.order_id
    INNER JOIN dbo.Customers c ON c.customer_id = o.customer_id
    INNER JOIN dbo.Order_items oi ON o.order_id = oi.order_id
    INNER JOIN dbo.Products pr ON oi.product_id = pr.product_id
    WHERE pr.product_name IN ('Laptop', 'Smartphone')							-- Filter for tech products 
      AND p.amount_paid >= 17000;														    -- Apply discount only for high-value payments >=17000
END;

--Execute Procedure ApplyDiscountForHighValueTechOrders
EXEC ApplyDiscountForHighValueTechOrders;
 -- ============================================================================================
-- Q7
--7a. Retreive customers who have placed atleast one order, using EXIST function

SELECT c.* 
FROM dbo.Customers c 
WHERE EXISTS (
	 SELECT TOP 1 1
	 FROM dbo.Orders o
	 WHERE o.customer_id = c.customer_id  -- Check if customer has at least one order
);

-- ===========================================================================
--7b. Most & the least payment method used in UK using JOIN

WITH PaymentStats AS (
    SELECT 
        p.payment_method AS PaymentMethod,										-- Get the payment method used
        COUNT(*) AS PaymentUsageStats											    -- Count how many times each payment method was used
    FROM dbo.Payments p
    INNER JOIN Orders o ON p.order_id = o.order_id							 -- Join Payments to Orders to link payment to specific orders
    INNER JOIN Customers c ON c.customer_id = o.customer_id		 -- Join Orders to Customers to filter by UK customers
    WHERE c.country = 'UK'																     -- Filter to only include customers from the UK
    GROUP BY p.payment_method	                                                         -- Group by payment method to get usage statistics per method
)
SELECT 
    PaymentMethod,			
    PaymentUsageStats	    -- Display the count of how many times the payment method was used
FROM PaymentStats
WHERE PaymentUsageStats = (SELECT MAX(PaymentUsageStats) FROM PaymentStats)  -- Filter for the most used payment method
   OR PaymentUsageStats = (SELECT MIN(PaymentUsageStats) FROM PaymentStats);        -- Filter for the least used payment method

-- ============================================================================
--7c. Using built-in date functions to determine the total number of orders placed each month

SELECT 
    DATEPART(YEAR, order_date) AS OrderYear,			 -- Extract the year from the order_date
    DATEPART(MONTH, order_date) AS OrderMonth,	 -- Extract the month from the order_date
    DATENAME(MONTH, order_date) AS MonthName,  -- Get the full name of the month (e.g., 'January', 'February')
    COUNT(*) AS MonthlyOrders										-- Count the total number of orders in each month
FROM Orders
GROUP BY 
    DATEPART(YEAR, order_date),			 
    DATEPART(MONTH, order_date),		 
    DATENAME(MONTH, order_date)		 
ORDER BY 
    OrderYear DESC,			-- Sort by year in descending order
    OrderMonth DESC		    -- Sort by month in descending order within each year

-- ==============================================================================
-- 7d. Total revenue generated per product

SELECT 
	oi.product_id AS ProductId,
	p.product_name AS ProductName,
	SUM(total_amount) AS GrossSales				-- Calculate the total sales for each product
FROM dbo.Order_items oi
INNER JOIN dbo.Products p ON oi.product_id = p.product_id
GROUP BY oi.product_id, p.product_name     -- Group by product ID and name

-- ===============================================================================
--7e. Find  Top 10 Customers with the Highest Amount Paid

SELECT TOP 10
	c.customer_id AS CustomerId,
	c.name AS CustomerName,
	SUM(p.amount_paid) AS TotalSpent  -- Calculate the total amount spent by each customer
FROM Customers c
INNER JOIN Orders o ON c.customer_id = o.customer_id
INNER JOIN Payments p ON o.order_id = p.order_id
GROUP BY c.customer_id, c.name
ORDER BY TotalSpent DESC -- Sort by total amount spent in descending order

-- =============================THE END===========================================
