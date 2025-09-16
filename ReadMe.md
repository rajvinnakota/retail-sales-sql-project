# Retail Sales SQL Project

## Overview

This project simulates a **retail sales database** and demonstrates SQL skills across **basic, analytical, and advanced queries**.
It includes **schema creation, seed data**, and a comprehensive set of queries for reporting and analysis.

---

## Project Structure

```text
retail-sales-sql-project/
│── 01_create_schema.sql       # Database and table creation
│── 02_seed_data.sql           # Sample data inserts
│── 03_queries.sql             # Basic, Analysis, and Advanced queries
└── README.md                  # Project documentation
```

---

## Database Schema

**Tables and Key Columns:**

- **Customers** (100 rows)  
  `CustomerID (PK), CustomerName, City, State, Email`

- **Products** (50 rows)  
  `ProductID (PK), ProductName, Category, Price, Cost`

- **Orders** (300 rows)  
  `OrderID (PK), CustomerID (FK), OrderDate, Shipper`

- **Order_Details** (962 rows)  
  `OrderDetailID (PK), OrderID (FK), ProductID (FK), Quantity, Discount`

- **Payments** (300 rows)  
  `PaymentID (PK), OrderID (FK), PaymentDate, PaymentMethod, Amount`

---

## Queries Overview

### 1. Basic Queries
- Show all Customers  
- Filter customers by city/state  
- List products by category or price  
- Orders with customer names, quantity, discounts  
- Payments and totals per order

### 2. Analysis Queries
- Top customers by spend  
- Top product categories by sales  
- Monthly revenue trends  
- Average order value per city  
- Payment method breakdown  
- Weighted discounts, basket size, shipper performance  
- Repeat customers, profit per category, top products by quantity sold

### 3. Advanced Queries
- Customer segmentation  
- Category contribution to total revenue  
- Top customers by profit  
- Month-over-Month revenue growth  
- Top products by profit percentage  
- Repeat customer revenue contribution

> All queries are organized in `03_queries.sql` with section headers for clarity.

---

## How to Run

1. Create the database and tables:

```sql
SOURCE 01_create_schema.sql;
```

2. Insert seed data:

```sql
SOURCE 02_seed_data.sql;
```

3. Run queries:

```sql
SOURCE 03_queries.sql;
```

---

## Notes

- All queries are compatible with MySQL 8+.  
- Seed data is provided to demonstrate query results realistically.  
- Designed for learning, testing, and portfolio purposes.

---

## Author

Raj Vinnakota

