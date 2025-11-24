-- Bắt đầu transaction
BEGIN;

-- a. Mua 2 sản phẩm:
-- i. product_id = 1, quantity = 2
UPDATE products
SET stock = stock - 2
WHERE product_id = '1';

-- ii. product_id = 2, quantity = 1
UPDATE products
SET stock = stock - 1
WHERE product_id = '2';

-- Kiểm tra xem có sản phẩm nào hết hàng không
IF (SELECT stock FROM products WHERE product_id = '1') < 0 OR (SELECT stock FROM products WHERE product_id = '2') < 0 THEN
    RAISE EXCEPTION 'Sản phẩm hết hàng';
END IF;

-- Tạo đơn hàng mới trong bảng orders
INSERT INTO orders (customer_name, total_amount, created_at)
VALUES ('Nguyen Van A', 0, NOW());

-- Lấy order_id vừa tạo
DECLARE last_order_id INT;
SELECT lastval() INTO last_order_id;

-- Thêm chi tiết sản phẩm vào order_items
INSERT INTO order_items (order_id, product_id, quantity, subtotal)
VALUES 
    (last_order_id, '1', 2, 2 * 100.00), -- giả sử giá 100.00
    (last_order_id, '2', 1, 1 * 200.00); -- giả sử giá 200.00

-- b. Cập nhật total_amount trong bảng orders
UPDATE orders
SET total_amount = (SELECT SUM(subtotal) FROM order_items WHERE order_id = last_order_id)
WHERE order_id = last_order_id;

-- c. Nếu thành công, COMMIT; nếu thất bại, ROLLBACK
COMMIT;

-- Giảm tồn kho sản phẩm 1 xuống 0
UPDATE products
SET stock = 0
WHERE product_id = '1';

-- Giảm tồn kho sản phẩm 1 xuống 0
UPDATE products
SET stock = 0
WHERE product_id = '1';
