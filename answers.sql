-- Database Design and Normalization Assignment
-- Question 1: Achieving 1NF (First Normal Form)

-- Create the original table
CREATE TABLE ProductDetail (
    OrderID INT,
    CustomerName VARCHAR(50),
    Products VARCHAR(100)
);

-- Insert sample data
INSERT INTO ProductDetail VALUES 
(101, 'John Doe', 'Laptop, Mouse'),
(102, 'Jane Smith', 'Tablet, Keyboard, Mouse'),
(103, 'Emily Clark', 'Phone');

-- Transform to 1NF by splitting multi-valued Products column
CREATE TABLE ProductDetail_1NF AS
SELECT 
    OrderID,
    CustomerName,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(Products, ',', numbers.n), ',', -1)) AS Product
FROM ProductDetail
CROSS JOIN (
    SELECT 1 AS n UNION ALL 
    SELECT 2 UNION ALL 
    SELECT 3 UNION ALL 
    SELECT 4
) numbers
WHERE numbers.n <= LENGTH(Products) - LENGTH(REPLACE(Products, ',', '')) + 1
ORDER BY OrderID, Product;

-- Display the 1NF result
SELECT * FROM ProductDetail_1NF;

-- Question 2: Achieving 2NF (Second Normal Form)

-- Create the original 1NF table
CREATE TABLE OrderDetails (
    OrderID INT,
    CustomerName VARCHAR(50),
    Product VARCHAR(50),
    Quantity INT
);

-- Insert sample data
INSERT INTO OrderDetails VALUES 
(101, 'John Doe', 'Laptop', 2),
(101, 'John Doe', 'Mouse', 1),
(102, 'Jane Smith', 'Tablet', 3),
(102, 'Jane Smith', 'Keyboard', 1),
(102, 'Jane Smith', 'Mouse', 2),
(103, 'Emily Clark', 'Phone', 1);

-- Transform to 2NF by removing partial dependencies
-- Create Orders table (CustomerName depends only on OrderID)
CREATE TABLE Orders AS
SELECT DISTINCT OrderID, CustomerName
FROM OrderDetails;

-- Create Order_Items table (Product and Quantity depend on full composite key)
CREATE TABLE Order_Items AS
SELECT OrderID, Product, Quantity
FROM OrderDetails;

-- Add primary keys to enforce integrity
ALTER TABLE Orders ADD PRIMARY KEY (OrderID);
ALTER TABLE Order_Items ADD PRIMARY KEY (OrderID, Product);

-- Display the 2NF results
SELECT 'Orders Table (2NF):' AS Table_Info;
SELECT * FROM Orders ORDER BY OrderID;

SELECT 'Order_Items Table (2NF):' AS Table_Info;
SELECT * FROM Order_Items ORDER BY OrderID, Product;
