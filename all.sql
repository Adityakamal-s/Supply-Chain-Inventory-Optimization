-- your code goes here
-- Create Products Table
CREATE TABLE Products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    cost REAL NOT NULL
);

-- Create Sales Table
CREATE TABLE Sales (
    sale_id INTEGER PRIMARY KEY,
    sale_date TEXT NOT NULL,
    product_id INTEGER,
    quantity_sold INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    store_location TEXT,
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Create Inventory Table
CREATE TABLE Inventory (
    inventory_id INTEGER PRIMARY KEY,
    product_id INTEGER,
    stock_quantity INTEGER NOT NULL,
    last_updated_date TEXT,
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Create Suppliers Table
CREATE TABLE Suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL,
    product_id INTEGER,
    delivery_time_days INTEGER,
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Insert Sample Data into Tables

-- Products
INSERT INTO Products (product_id, product_name, category, cost) VALUES
(1, 'Laptop Pro', 'Electronics', 850.00),
(2, 'Gaming Mouse', 'Electronics', 25.00),
(3, 'T-Shirt', 'Apparel', 10.00),
(4, 'Jeans', 'Apparel', 30.00),
(5, 'Coffee Mug', 'Home Goods', 5.00),
(6, 'Smartwatch', 'Electronics', 120.00);

-- Sales
INSERT INTO Sales (sale_id, sale_date, product_id, quantity_sold, unit_price, store_location) VALUES
(101, '2025-08-01', 1, 1, 1000.00, 'New York'),
(102, '2025-08-02', 3, 5, 15.00, 'Los Angeles'),
(103, '2025-08-03', 2, 2, 40.00, 'New York'),
(104, '2025-08-04', 4, 3, 50.00, 'Chicago'),
(105, '2025-08-05', 1, 1, 950.00, 'Los Angeles'),
(106, '2025-08-06', 5, 10, 8.00, 'Chicago'),
(107, '2025-08-07', 2, 1, 40.00, 'Chicago'),
(108, '2025-08-08', 3, 2, 15.00, 'New York'),
(109, '2025-07-20', 6, 1, 150.00, 'New York'), -- A sale from last month
(110, '2025-07-25', 6, 1, 150.00, 'Los Angeles'); -- Another sale from last month

-- Inventory
INSERT INTO Inventory (inventory_id, product_id, stock_quantity, last_updated_date) VALUES
(201, 1, 5, '2025-08-20'),
(202, 2, 10, '2025-08-20'),
(203, 3, 50, '2025-08-20'),
(204, 4, 15, '2025-08-20'),
(205, 5, 5, '2025-08-20'), -- Low stock
(206, 6, 2, '2025-08-20'); -- Very low stock

-- Suppliers
INSERT INTO Suppliers (supplier_id, supplier_name, product_id, delivery_time_days) VALUES
(301, 'TechCorp', 1, 7),
(302, 'TechCorp', 2, 5),
(303, 'Apparel Inc.', 3, 10),
(304, 'Apparel Inc.', 4, 10),
(305, 'HomeGoods Co.', 5, 3),
(306, 'Electronics Pro', 6, 14);
 
SELECT
    p.category,
    SUM(s.quantity_sold * s.unit_price) AS total_revenue,
    SUM(s.quantity_sold * (s.unit_price - p.cost)) AS total_profit
FROM
    Sales s
JOIN
    Products p ON s.product_id = p.product_id
GROUP BY
    p.category
ORDER BY
    total_profit DESC;

WITH ProductSales AS (
    SELECT
        product_id,
        SUM(quantity_sold) AS total_sold_quantity
    FROM
        Sales
    GROUP BY
        product_id
),
CurrentInventory AS (
    SELECT
        product_id,
        stock_quantity AS current_stock
    FROM
        Inventory
)
SELECT
    p.product_name,
    ps.total_sold_quantity,
    ci.current_stock,
    -- Calculate Inventory Turnover Rate (Total Sold / Current Stock)
    ROUND(CAST(ps.total_sold_quantity AS REAL) / ci.current_stock, 2) AS inventory_turnover_rate
FROM
    ProductSales ps
JOIN
    CurrentInventory ci ON ps.product_id = ci.product_id
JOIN
    Products p ON ps.product_id = p.product_id
ORDER BY
    inventory_turnover_rate DESC
LIMIT 5;
WITH RecentSales AS (
    SELECT
        product_id,
        SUM(quantity_sold) AS last_30_days_sold
    FROM
        Sales
    -- Assumes sale_date is in 'YYYY-MM-DD' format and your SQL dialect supports DATE()
    WHERE
        sale_date >= DATE('2025-08-25', '-30 days')
    GROUP BY
        product_id
)
SELECT
    p.product_name,
    rs.last_30_days_sold,
    i.stock_quantity AS current_stock,
    s.delivery_time_days,
    -- Calculate estimated stock needed to cover demand during delivery time
    (rs.last_30_days_sold / 30.0 * s.delivery_time_days) AS projected_demand
FROM
    RecentSales rs
JOIN
    Inventory i ON rs.product_id = i.product_id
JOIN
    Products p ON rs.product_id = p.product_id
JOIN
    Suppliers s ON p.product_id = s.product_id
-- Flag products where current stock is less than projected demand (with a 20% buffer)
WHERE
    i.stock_quantity < (rs.last_30_days_sold / 30.0 * s.delivery_time_days) * 1.2
ORDER BY
    (rs.last_30_days_sold / 30.0 * s.delivery_time_days) - i.stock_quantity DESC;
    SELECT
    p.product_name,
    p.category,
    i.stock_quantity AS current_stock,
    COALESCE(SUM(s.quantity_sold), 0) AS total_sold_last_year
FROM
    Inventory i
LEFT JOIN
    Sales s ON i.product_id = s.product_id
        AND s.sale_date >= DATE('2025-08-25', '-1 year')
JOIN
    Products p ON i.product_id = p.product_id
GROUP BY
    p.product_name, p.category, i.stock_quantity
HAVING
    -- Condition to find slow-moving items (e.g., sold less than 5% of current stock in the last year)
    COALESCE(SUM(s.quantity_sold), 0) < i.stock_quantity * 0.05
ORDER BY
    current_stock DESC
LIMIT 10;