CREATE SCHEMA ss9_bai7;


-- Customers
CREATE TABLE ss9_bai7.customers (
                                    customer_id SERIAL PRIMARY KEY,
                                    name VARCHAR(100) NOT NULL,
                                    email VARCHAR(100) UNIQUE NOT NULL
);

-- Orders
CREATE TABLE ss9_bai7.orders (
                                 order_id SERIAL PRIMARY KEY,
                                 customer_id INT REFERENCES ss9_bai7.customers(customer_id),
                                 amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
                                 order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Thêm 100 khách hàng
INSERT INTO ss9_bai7.customers(name, email)
SELECT
    'Customer ' || i,
    'customer' || i || '@gmail.com'
FROM generate_series(1,100) AS i;

-- Thêm 100 đơn hàng
INSERT INTO ss9_bai7.orders(customer_id, amount, order_date)
SELECT
    (RANDOM() * 99 + 1)::INT,
    ROUND((100000 + RANDOM() * 900000)::NUMERIC, 2),
    CURRENT_DATE - ((RANDOM() * 30)::INT)
FROM generate_series(1,100);

-- Procedure thêm đơn hàng
CREATE OR REPLACE PROCEDURE ss9_bai7.add_order(
    p_customer_id INT,
    p_amount NUMERIC
)
    LANGUAGE plpgsql
AS $$
BEGIN
    -- Kiểm tra khách hàng có tồn tại không
    IF NOT EXISTS (
        SELECT 1
        FROM ss9_bai7.customers
        WHERE customer_id = p_customer_id
    ) THEN
        RAISE EXCEPTION 'Customer ID % does not exist', p_customer_id;
END IF;

    -- Thêm đơn hàng
INSERT INTO ss9_bai7.orders(customer_id, amount, order_date)
VALUES (p_customer_id, p_amount, CURRENT_TIMESTAMP);
raise notice 'Thêm đơn hàng thành công';
exception
when others then
    raise exception 'Lỗi xảy ra: %',SQLERRM;
END;
$$;

-- Test thành công
CALL ss9_bai7.add_order(1, 500000);

-- Test lỗi
CALL ss9_bai7.add_order(999, 500000);