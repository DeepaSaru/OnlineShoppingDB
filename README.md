OnlineShoppingDB — Project README

Project overview - We are acting as a database consultant for an online shopping site. This project shows how to build a relational database from five CSV files 
(an excerpt of a real-world dataset), enforce keys and relationships, and answer analytic questions with SQL.

Database name: OnlineShoppingDB
Tables (use these exact names and keep column names as in the CSVs):

1. Customers
2. Products
3. Orders
4. Orders_items
5. Payments

Each file contains 120 rows unless otherwise specified.

Customer.csv
Columns: customer_id, name, email, phone, country
customer_id is the unique primary key.

Product.csv
Columns: product_id, product_name, category, price
product_id is the unique primary key.

Orders.csv
Columns: order_id, customer_id, order_date
order_id is the unique primary key.

Order_items.csv
Columns: order_item_id, order_id, product_id, quantity, price_each, Total_price, Total_amount
order_item_id is the unique primary key.

Total_amount is the aggregated amount when an order includes multiple products.

Payments.csv
Columns: payment_id, order_id, payment_date, payment_method, Amount_paid
payment_id is the unique primary key.

Objectives / Tasks

Create the database and import the five CSV files.
Create a database named OnlineShoppingDB and create the five tables with the exact column names as in the CSVs so the provided loader scripts can be re-run.
Add appropriate primary keys and foreign key constraints to represent relationships between tables (e.g. Orders.customer_id → Customers.customer_id, Order_items.order_id → Orders.order_id, Order_items.product_id → Products.product_id, Payments.order_id → Orders.order_id).
Produce an ER (database) diagram showing the five tables and their relationships; include the diagram image with your submission.

    Q1 : Return the name and country of customers who made orders with a total amount between £500 and £1000.
    
    Q2 : Calculate the total amount paid by customers from the UK who purchased more than three products in an order.
    
    Q3 : Return the highest and second-highest Amount_paid from customers in UK or Australia after applying VAT of 12.2% (i.e., Amount_paid * (1 + 0.122)); round results to the nearest integer.
    
    Q4 : Return a list of distinct product_name and the total_quantity purchased for each product; sort by total_quantity.
    
    Q5 : Stored procedure: Create a stored procedure that updates Amount_paid (applies a 5% discount) for all orders where the customer purchased either a laptop or smartphone, and the Amount_paid for the order is >= £17,000.

Own queries & analysis: Write at least five additional SQL queries of your own and include a brief explanation for each result. 
Your set of queries must include at least once each of the following:

    a. A nested query using EXISTS or IN
    
    b. Use of JOINs
    
    c. Use of system functions (e.g. date functions, string functions, aggregate functions)
    
    d. Use of GROUP BY, HAVING, and ORDER BY where relevant
