-- ====================
-- BASIC QUERIES
-- ====================

-- Show all Customers
SELECT	*
FROM	Customers;

-- Show all customers in Hyderabad
SELECT	*
FROM	Customers
WHERE	city = 'Hyderabad';

-- Show all customers in Maharashtra
SELECT	*
FROM	Customers
WHERE	State = 'Maharashtra';

-- Show all Electronics Products
SELECT	*
FROM	Products
WHERE	Category = 'Electronics';

-- Products priced above 1000
SELECT	*
FROM	Products
WHERE	Price > 1000; 

-- All orders with customer names
SELECT	c.CustomerName, o.OrderID, o.OrderDate, o.Shipper
FROM	Customers c INNER JOIN orders o
		ON c.CustomerID = o.CustomerID;
        
-- Orders Placed in August 2025
SELECT	*
FROM	orders
WHERE OrderDate BETWEEN '2025-08-01' AND '2025-08-31';

-- Total Quantity per order
SELECT	o.OrderID, SUM(od.Quantity) AS Total_Quantity
FROM	order_details od INNER JOIN orders o
		ON od.OrderID = o.OrderID
GROUP BY o.OrderID;

-- Orders with products and quantity
SELECT	o.OrderID, c.CustomerName, p.ProductName, od.Quantity, od.Discount
FROM	Orders o
				JOIN Customers c ON o.CustomerID = c.CustomerID
				JOIN Order_Details od ON o.OrderID = od.OrderID
				JOIN Products p ON od.ProductID = p.ProductID;

-- Orders with discount > 10%
SELECT	o.OrderID, c.CustomerName, p.ProductName, od.Discount
FROM	Orders o
				JOIN Customers c ON o.CustomerID = c.CustomerID
				JOIN Order_Details od ON o.OrderID = od.OrderID
				JOIN Products p ON od.ProductID = p.ProductID
WHERE	Discount > 10;

-- Payments and their orders
SELECT	pm.PaymentID, o.OrderID, c.CustomerName, pm.Amount, pm.PaymentMethod
FROM	payments pm
		JOIN Orders o ON pm.OrderID = o.OrderID
        JOIN Customers c ON o.CustomerID = c.customerID ;

-- Payments over 1000
SELECT	*
FROM	Payments     
WHERE	Amount > 1000;

-- Count of orders per customer

SELECT	CustomerID, COUNT(*) as Num_Orders
FROM	Orders
GROUP BY CustomerID
ORDER BY Num_Orders DESC;

-- Orders with total quantity over 10
SELECT	o.OrderID, SUM(od.Quantity) as Total_Quantity
FROM	Orders o JOIN Order_Details OD
		ON o.OrderID = od.OrderID     
GROUP BY o.OrderID
HAVING Total_Quantity > 10;

-- ====================
-- ANALYSIS QUERIES
-- ====================

-- Top 10 customers by total spend
SELECT	c.CustomerName, SUM(od.Quantity * (p.Price - od.Discount)) AS total_spend
FROM	Customers c
					JOIN Orders o ON c.CustomerID = o.CustomerID
					JOIN Order_Details od ON od.OrderID = o.OrderID                    
                    JOIN Products p ON p.ProductID = od.ProductID
GROUP BY c.CustomerName
ORDER BY total_spend DESC
LIMIT 10;	

-- Top 3 product categories by sales
SELECT	p.Category, SUM(od.Quantity * (p.Price - od.Discount)) AS total_sales
FROM	Order_Details od INNER JOIN Products p
		ON od.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY total_sales DESC
LIMIT 3;

-- Monthly revenue trend
SELECT	DATE_FORMAT(o.OrderDate, '%y-%m') AS Month,
		SUM(od.Quantity * (p.Price - od.Discount)) AS total_revenue
FROM	Orders o
		JOIN Order_Details od ON o.OrderID = od.OrderID
        JOIN Products p ON od.ProductID = p.ProductID
GROUP BY Month
ORDER BY Month;

-- Average order value per city
SELECT	c.City,
		ROUND(SUM(od.Quantity * (p.Price - od.Discount)) / COUNT(DISTINCT o.OrderID),2) AS Avg_order_value
FROM	Customers c
		JOIN Orders o ON c.CustomerID = o.CustomerID
        JOIN Order_Details od ON o.OrderID = od.OrderID
        JOIN Products p ON p.ProductID = od.ProductID
GROUP BY c.City
ORDER BY Avg_order_value DESC;

-- Payment method breakdown City-wise
SELECT	c.City, pm.PaymentMethod, SUM(pm.Amount) AS Total_Revenue
FROM	Payments pm
		JOIN Orders o ON pm.OrderID = o.OrderID
        JOIN Customers c ON o.CustomerID = c.CustomerID
GROUP BY c.City, pm.PaymentMethod
ORDER BY c.City, Total_Revenue DESC;

-- Weighted Average Discount 
SELECT	p.Category,
		ROUND(SUM(od.Discount * od.Quantity) / Sum(od.Quantity), 2) AS Weighted_Avg_Discount
FROM	Order_Details od JOIN Products p 
		ON od.ProductID= p.ProductID
GROUP BY p.Category
ORDER BY Weighted_Avg_Discount DESC;

-- City-wise revenue
SELECT	c.City,
		SUM(od.Quantity * (p.Price - od.Discount)) AS City_Revenue,
        COUNT(DISTINCT o.OrderID) AS Num_Orders
FROM	Customers c
		JOIN Orders o ON c.CustomerID = o.CustomerID
        JOIN Order_Details od ON o.OrderID = od.OrderID
        JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.City
ORDER BY City_Revenue DESC;

-- Average Basket Size
SELECT	ROUND(AVG(ItemsInOrder),2) AS AvgBasketSize
FROM	(
		SELECT	o.OrderID,
			    SUM(od.Quantity) AS ItemsInOrder
		FROM	Orders o JOIN Order_Details od 
        ON o.OrderID = od.OrderID
		GROUP BY o.OrderID
		) AS sub;

-- Shipper Performance
SELECT	o.Shipper, 
		SUM(od.Quantity * (p.Price - od.Discount)) AS total_revenue,
        COUNT(DISTINCT o.OrderID) AS Num_Orders
FROM	Orders o
		JOIN Order_Details od ON o.OrderID = od.OrderID
        JOIN Products p ON od.ProductID = p.ProductID
GROUP BY o.Shipper
ORDER BY total_revenue DESC;

-- Repeat Customers
SELECT	c.CustomerID, c.CustomerName, COUNT(o.OrderID) AS Num_Orders
FROM	Customers c JOIN Orders O
		ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID
HAVING Num_Orders > 1
ORDER BY Num_Orders DESC;

-- Profit per product category
SELECT	p.Category,
		SUM(od.Quantity * (p.Price - od.Discount - p.Cost)) AS total_profit
FROM	Products p JOIN Order_Details od
		ON p.ProductID = od.ProductID
GROUP BY p.Category
ORDER BY total_profit DESC;

-- Top 10 Products by Quantity Sold
SELECT	p.ProductName, SUM(od.Quantity) AS Total_Quantity
FROM	Products p JOIN Order_Details od
		ON p.ProductID = od.ProductID
GROUP BY p.ProductName
ORDER BY Total_Quantity DESC
LIMIT 10;

-- ====================
-- ADVANCED QUERIES
-- ====================

-- Customer Segmentation
WITH cr AS (SELECT	c.CustomerID, c.CustomerName,
					SUM(od.Quantity * (p.Price - od.Discount)) AS total_revenue
			FROM	Customers c
					JOIN Orders o ON c.CustomerID = o.CustomerID
					JOIN Order_Details od ON od.OrderID = o.OrderID                    
					JOIN Products p ON p.ProductID = od.ProductID
			GROUP BY c.CustomerID)

SELECT	*,CASE
			WHEN total_revenue > 20000 THEN 'High Value'
            WHEN total_revenue BETWEEN 10000 AND 20000 THEN 'Mid Value'
            ELSE 'Low Value'
		  END AS Customer_Segment            
FROM	cr
ORDER BY total_revenue DESC;

-- Category Contribution to Total Revenue
WITH CategoryRevenue AS (SELECT	p.Category,
								SUM(od.Quantity * (p.Price - od.Discount)) AS category_revenue
						FROM	Products p JOIN Order_Details od
								ON p.ProductID = od.ProductID
						GROUP BY p.Category),
                        
TotalRevenue AS (SELECT	SUM(category_revenue) AS total_revenue
				FROM	CategoryRevenue)
                
SELECT	cr.Category, cr.category_revenue,
		ROUND((cr.category_revenue/ tr.total_revenue) * 100,2) AS revenue_pct
FROM	CategoryRevenue cr CROSS JOIN TotalRevenue tr
ORDER BY revenue_pct;
        
-- Top customers by profit
WITH CustomerProfit AS(SELECT	c.CustomerID, c.CustomerName,
								SUM(od.Quantity * (p.Price - od.Discount - p.Cost)) AS profit
						FROM	Customers c
								JOIN Orders o ON c.CustomerID = o.CustomerID
								JOIN Order_Details od ON od.OrderID = o.OrderID                    
								JOIN Products p ON p.ProductID = od.ProductID
						GROUP BY c.CustomerID, c.CustomerName)

SELECT	*,
		RANK() OVER(ORDER BY profit DESC) AS profit_rank
FROM    CustomerProfit;     

-- Month-over-Month Revenue Growth
WITH MonthlyRevenue AS (SELECT	DATE_FORMAT(OrderDate, '%y - %m') AS Month,
								SUM(od.Quantity * (p.Price - od.Discount)) AS Revenue
						FROM	Orders o
								JOIN Order_Details od ON o.OrderID = od.OrderID
								JOIN Products P ON od.ProductID = p.ProductID
						GROUP BY Month)
SELECT	Month,
		Revenue,
        LAG(Revenue) OVER (ORDER BY Month) AS PrevMonthRevenue,
        ROUND((Revenue - LAG(Revenue) OVER (ORDER BY Month))/LAG(Revenue) OVER (ORDER BY Month) * 100,2) AS MoM_Growth
FROM	MonthlyRevenue;                        

-- Top 10 products by profit %
SELECT	p.ProductID, p.ProductName,
		ROUND(SUM(od.Quantity * (p.Price - od.Discount - p.Cost))/ SUM(od.Quantity * p.Price) * 100,2) AS Profit_pct
FROM	Products p JOIN Order_Details od
		ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY Profit_pct DESC
LIMIT 10;

-- Repeat Customer Revenue Contribution
WITH RepeatCustomers AS (SELECT	CustomerID
						FROM	Orders
						GROUP BY CustomerID
						HAVING COUNT(OrderID) > 1),
                        
     RepeatRevenue AS (SELECT SUM(od.Quantity * (p.Price - od.Discount)) AS Repeat_Revenue
					   FROM   Orders o
					   JOIN Order_Details od ON o.OrderID = od.OrderID
					   JOIN Products p ON p.ProductID = od.ProductID
					   JOIN RepeatCustomers rc ON o.CustomerID = rc.CustomerID),
                       
     TotalRevenue AS (SELECT SUM(od.Quantity * (p.Price - od.Discount)) AS Total_Revenue                  
                      FROM   Orders o
					   JOIN Order_Details od ON o.OrderID = od.OrderID
					   JOIN Products p ON p.ProductID = od.ProductID)
                       
SELECT	(rr.Repeat_Revenue/ tr.Total_Revenue) * 100 AS Repeat_Revenue_Pct
FROM	RepeatRevenue rr CROSS JOIN TotalRevenue tr;                     