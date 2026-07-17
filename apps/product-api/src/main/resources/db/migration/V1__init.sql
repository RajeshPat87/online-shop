CREATE TABLE products (
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(255)  NOT NULL,
    description VARCHAR(500),
    price       NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock       INTEGER       NOT NULL DEFAULT 0 CHECK (stock >= 0),
    category    VARCHAR(100)
);

INSERT INTO products (name, description, price, stock, category) VALUES
('Mechanical Keyboard', 'Hot-swappable 75% keyboard, brown switches', 6499.00, 25, 'Electronics'),
('Wireless Mouse',      'Ergonomic 2.4GHz mouse, 6 buttons',          1299.00, 60, 'Electronics'),
('USB-C Hub',           '7-in-1 hub with HDMI and PD charging',       2499.00, 40, 'Accessories'),
('Laptop Stand',        'Aluminium adjustable stand',                 1799.00, 30, 'Accessories'),
('Noise-Cancel Headset','Over-ear ANC headset, 30h battery',          8999.00, 15, 'Audio');
