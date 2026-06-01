USE md2;

-- =================================================================
-- 1. KHỞI TẠO CẤU TRÚC BẢNG DỮ LIỆU MỞ RỘNG (NẾU CHƯA CÓ)
-- =================================================================

DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    customer_id INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products_demo(product_id) -- Liên kết bảng sản phẩm ở bài trước
);

-- Thêm dữ liệu mẫu ban đầu cho hệ thống hoạt động ổn định
INSERT INTO customers (customer_name, email) VALUES
('Nguyễn Văn A', 'nguyenvana@gmail.com'),
('Trần Thị B', 'tranthib@gmail.com'),
('Lê Văn C', 'levanc@gmail.com');

INSERT INTO orders (customer_id) VALUES (1), (2);

INSERT INTO order_details (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 15000000.00), -- Nguyễn Văn A mua Tivi Sony
(2, 2, 2, 12500000.00); -- Trần Thị B mua 2 Tủ lạnh Samsung


-- =================================================================
-- 2. THỰC HIỆN CÁC YÊU CẦU THAO TÁC VÀ TRUY VẤN DỮ LIỆU
-- =================================================================

-- Yêu cầu 1: Thêm 2 khách hàng mới vào bảng customers
INSERT INTO customers (customer_name, email) VALUES
('Phạm Minh Đức', 'phamminhduc@gmail.com'),
('Hoàng Thanh Hương', 'hoangthanhhuong@gmail.com');


-- Yêu cầu 2: Liệt kê những khách hàng đã có ít nhất một đơn hàng (Sử dụng INNER JOIN hoặc DISTINCT)
SELECT DISTINCT 
    c.customer_id, 
    c.customer_name, 
    c.email
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;


-- Yêu cầu 3: Tìm những khách hàng chưa từng đặt đơn hàng nào (Sử dụng LEFT JOIN kết hợp IS NULL)
SELECT 
    c.customer_id, 
    c.customer_name, 
    c.email
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- Yêu cầu 4: Tính toán tổng doanh thu mà mỗi khách hàng đã mang lại (GROUP BY và SUM)
SELECT 
    c.customer_id, 
    c.customer_name, 
    IFNULL(SUM(od.quantity * od.price), 0) AS total_revenue
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_details od ON o.order_id = od.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_revenue DESC;


-- Yêu cầu 5: Xác định khách hàng đã mua sản phẩm có giá cao nhất (Sử dụng Subquery)
SELECT DISTINCT 
    c.customer_id, 
    c.customer_name, 
    c.email
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_details od ON o.order_id = od.order_id
WHERE od.price = (SELECT MAX(price) FROM order_details);