-- ============================================
-- قاعدة بيانات متجر نجمة الخليج (متجر وهمي)
-- ============================================

-- 1) إنشاء القاعدة
CREATE DATABASE najmat_alkhaleej_store;
USE najmat_alkhaleej_store;

-- 2) إنشاء الجداول (الأب أولا ثم التابعة)
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    product_id  INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    name        VARCHAR(200) NOT NULL,
    price       DECIMAL(10,2) NOT NULL,
    stock_qty   INT NOT NULL DEFAULT 0,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    phone       VARCHAR(20),
    city        VARCHAR(80)
);

CREATE TABLE orders (
    order_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'pending',
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT NOT NULL,
    amount     DECIMAL(10,2) NOT NULL,
    method     VARCHAR(30) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 3) بيانات تجريبية
INSERT INTO categories (name) VALUES
('إلكترونيات'), ('ملابس'), ('أحذية'), ('أدوات منزلية'), ('كتب');

INSERT INTO products (category_id, name, price, stock_qty) VALUES
(1, 'سماعة بلوتوث', 149.00, 50),
(1, 'شاحن سريع',     59.00, 120),
(2, 'قميص قطني',     89.00, 80),
(3, 'حذاء رياضي',   199.00, 40),
(5, 'رواية عربية',   45.00, 100);

INSERT INTO customers (full_name, email, phone, city) VALUES
('أحمد محمد',     'ahmed@example.com',  '0500000000', 'الرياض'),
('سارة العتيبي',  'sara@example.com',   '0511111111', 'جدة'),
('خالد الغامدي',  'khaled@example.com', '0522222222', 'الدمام'),
('نورة القحطاني', 'noura@example.com',  '0533333333', 'الرياض'),
('فهد الشمري',    'fahad@example.com',  '0544444444', 'أبها');

INSERT INTO orders (customer_id, order_date, status, total_amount) VALUES
(1, '2026-12-04', 'paid',      208.00),
(2, '2026-12-01', 'paid',      199.00),
(3, '2026-12-02', 'shipped',   104.00),
(4, '2026-12-03', 'pending',   149.00),
(5, '2026-12-04', 'delivered',  45.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 149.00),
(1, 2, 1,  59.00),
(2, 4, 1, 199.00),
(3, 5, 1,  45.00),
(3, 2, 1,  59.00),
(4, 1, 1, 149.00),
(5, 5, 1,  45.00);

INSERT INTO payments (order_id, amount, method) VALUES
(1, 208.00, 'card'),
(2, 199.00, 'card'),
(3, 104.00, 'wallet'),
(4, 149.00, 'cash_on_delivery'),
(5,  45.00, 'bank_transfer');

-- 4) استعلامات للتجربة

-- المنتجات من الأغلى إلى الأرخص (ORDER BY)
SELECT name, price FROM products ORDER BY price DESC;

-- المنتج مع فئته (JOIN)
SELECT p.name AS product, c.name AS category, p.price
FROM products p
JOIN categories c ON c.category_id = p.category_id;

-- إجمالي مبيعات المتجر (SUM)
SELECT SUM(total_amount) AS total_sales FROM orders;

-- متوسط سعر المنتجات (AVG)
SELECT AVG(price) AS avg_price FROM products;

-- مجموع ومتوسط مشتريات كل عميل
SELECT cu.full_name,
       COUNT(o.order_id)   AS orders_count,
       SUM(o.total_amount) AS total_spent,
       AVG(o.total_amount) AS avg_order
FROM customers cu
JOIN orders o ON o.customer_id = cu.customer_id
GROUP BY cu.customer_id, cu.full_name
ORDER BY total_spent DESC;
