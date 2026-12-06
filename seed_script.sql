/*
====================================================================
INSERT FUNCTIONS (one per table)
Each function takes the number of rows to insert. Every field has its
own list of sample values, and each row picks one random value per list.

Run order matters because of the foreign keys:
  1. insert_categories
  2. insert_products
  3. insert_customers
  4. insert_orders
  5. insert_order_details
====================================================================
*/

-- =================================================================
-- 1. Category
-- =================================================================
CREATE OR REPLACE FUNCTION insert_categories(p_rows INTEGER)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_names TEXT[] := ARRAY[
	    'Electronics', 'Books', 'Clothing', 'Home & Kitchen', 'Toys',
	    'Sports & Outdoors', 'Beauty', 'Automotive', 'Garden', 'Groceries',
	    'Health & Wellness', 'Pet Supplies', 'Office Supplies', 'Baby & Toddler', 'Jewelry',
	    'Watches', 'Shoes & Footwear', 'Handbags & Wallets', 'Luggage & Travel Gear', 'Musical Instruments',
	    'Video Games', 'Movies & TV', 'Music & Vinyl', 'Arts & Crafts', 'Sewing & Fabric',
	    'Tools & Home Improvement', 'Industrial & Scientific', 'Furniture', 'Bedding & Linens', 'Bath & Towels',
	    'Home Decor', 'Lighting', 'Storage & Organization', 'Appliances', 'Smart Home',
	    'Computers & Laptops', 'Computer Components', 'Networking & Wi-Fi', 'Software', 'Cell Phones & Accessories',
	    'Cameras & Photography', 'Audio & Headphones', 'Televisions & Home Theater', 'Wearable Technology', 'Drones & RC',
	    'Collectibles & Fine Art', 'Antiques', 'Board Games & Puzzles', 'Party Supplies', 'Gift Cards',
	    'Personal Care', 'Skin Care', 'Hair Care', 'Makeup & Cosmetics', 'Fragrances & Perfumes',
	    'Vitamins & Supplements', 'Medical Supplies', 'Fitness & Exercise', 'Camping & Hiking', 'Cycling',
	    'Fishing & Hunting', 'Water Sports', 'Winter Sports', 'Team Sports', 'Golf',
	    'Car Parts & Accessories', 'Motorcycle & Powersports', 'Tires & Wheels', 'Car Care & Detailing', 'RV & Marine',
	    'Patio & Outdoor Living', 'Pools & Hot Tubs', 'Grills & Outdoor Cooking', 'Plants & Seeds', 'Lawn Care',
	    'Beverages', 'Coffee & Tea', 'Snacks & Candy', 'Bakery & Bread', 'Dairy & Eggs',
	    'Meat & Seafood', 'Produce', 'Frozen Foods', 'Pantry Staples', 'Gourmet & Specialty Food',
	    'Wine, Beer & Spirits', 'Stationery & Paper', 'School Supplies', 'Printers & Ink', 'Safety & Security',
	    'Cleaning & Household', 'Laundry Supplies', 'Hardware & Fasteners', 'Plumbing', 'Electrical',
	    'Costumes & Cosplay', 'Maternity', 'Eyewear & Sunglasses', 'Subscription Boxes', 'Digital Content'
	];
    i INTEGER;
BEGIN
    FOR i IN 1..p_rows LOOP
        INSERT INTO Category (category_name)
        VALUES (v_names[1 + floor(random() * array_length(v_names, 1))::INT]);
    END LOOP;

    RAISE NOTICE 'Inserted % rows into Category', p_rows;
END;
$$;


-- =================================================================
-- 2. Product
-- =================================================================
CREATE OR REPLACE FUNCTION insert_products(p_rows INTEGER)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_category_ids  INTEGER[];
    v_names         TEXT[] := ARRAY[
        'Wireless Mouse', 'Mechanical Keyboard', 'USB-C Cable', 'Desk Lamp',
        'Water Bottle', 'Running Shoes', 'Backpack', 'Coffee Maker',
        'Bluetooth Speaker', 'Yoga Mat', 'Notebook', 'Sunglasses', 'Camera'
    ];
    v_descriptions  TEXT[] := ARRAY[
        'High quality and durable', 'Best seller this season',
        'Compact and lightweight', 'Great value for money',
        'Limited edition', 'Eco-friendly materials', 'Camera', NULL
    ];
    v_prices        NUMERIC[] := ARRAY[4.99, 9.50, 15.00, 24.99, 49.90, 79.00, 129.99, 249.00, 599.99];
    v_stocks        INTEGER[] := ARRAY[0, 5, 10, 25, 50, 100, 250, 500, 1000];
    i INTEGER;
BEGIN
    SELECT array_agg(category_id) INTO v_category_ids FROM Category;

    IF v_category_ids IS NULL THEN
        RAISE EXCEPTION 'Category table is empty. Run insert_categories() first.';
    END IF;

    FOR i IN 1..p_rows LOOP
        INSERT INTO Product (category_id, name, description, price, stock_quantity)
        VALUES (
            v_category_ids[1 + floor(random() * array_length(v_category_ids, 1))::INT],
            v_names[1 + floor(random() * array_length(v_names, 1))::INT],
            v_descriptions[1 + floor(random() * array_length(v_descriptions, 1))::INT],
            v_prices[1 + floor(random() * array_length(v_prices, 1))::INT],
            v_stocks[1 + floor(random() * array_length(v_stocks, 1))::INT]
        );
    END LOOP;

    RAISE NOTICE 'Inserted % rows into Product', p_rows;
END;
$$;


-- =================================================================
-- 3. Customer
-- =================================================================
CREATE OR REPLACE FUNCTION insert_customers(p_rows INTEGER)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_first_names TEXT[] := ARRAY[
        'Ahmed', 'Mohamed', 'Sara', 'Mona', 'Omar', 'Laila',
        'John', 'Emma', 'Liam', 'Olivia', 'Noah', 'Sophia'
    ];
    v_last_names  TEXT[] := ARRAY[
        'Hassan', 'Ali', 'Ibrahim', 'Mahmoud', 'Smith', 'Johnson',
        'Brown', 'Taylor', 'Wilson', 'Khaled', 'Nasser', 'Garcia'
    ];
    v_domains     TEXT[] := ARRAY['example.com', 'mail.com', 'test.org', 'shop.net'];
    -- sample bcrypt-style hashes (60 chars), not real passwords
    v_passwords   TEXT[] := ARRAY[
        '$2b$12$abcdefghijklmnopqrstuuABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789a',
        '$2b$12$zyxwvutsrqponmlkjihgfeZYXWVUTSRQPONMLKJIHGFEDCBA9876543210b',
        '$2b$12$1234567890abcdefghijklMNOPQRSTUVWXYZabcdefghijklmnopqrstuvc'
    ];
    v_first       TEXT;
    v_last        TEXT;
    i INTEGER;
BEGIN
    FOR i IN 1..p_rows LOOP
        v_first := v_first_names[1 + floor(random() * array_length(v_first_names, 1))::INT];
        v_last  := v_last_names[1 + floor(random() * array_length(v_last_names, 1))::INT];

        INSERT INTO Customer (first_name, last_name, email, password)
        VALUES (
            v_first,
            v_last,
            -- random md5 suffix keeps the UNIQUE email constraint safe across calls
            lower(v_first || '.' || v_last || '.' ||
                  substr(md5(random()::TEXT || clock_timestamp()::TEXT), 1, 8) || '@' ||
                  v_domains[1 + floor(random() * array_length(v_domains, 1))::INT]),
            v_passwords[1 + floor(random() * array_length(v_passwords, 1))::INT]
        );
    END LOOP;

    RAISE NOTICE 'Inserted % rows into Customer', p_rows;
END;
$$;


-- =================================================================
-- 4. Orders
-- =================================================================
CREATE OR REPLACE FUNCTION insert_orders(p_rows INTEGER)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_customer_ids INTEGER[];
    v_dates        TIMESTAMPTZ[] := ARRAY[
        '2025-01-15 10:30:00+00', '2025-03-02 14:05:00+00', '2025-05-20 09:45:00+00',
        '2025-07-11 18:20:00+00', '2025-09-30 21:10:00+00', '2025-11-25 12:00:00+00',
        '2026-01-08 08:15:00+00', '2026-04-17 16:40:00+00'
    ]::TIMESTAMPTZ[];
    v_totals       NUMERIC[] := ARRAY[0, 9.99, 25.50, 49.90, 120.00, 249.99, 575.00, 1299.99];
    i INTEGER;
BEGIN
    SELECT array_agg(customer_id) INTO v_customer_ids FROM Customer;

    IF v_customer_ids IS NULL THEN
        RAISE EXCEPTION 'Customer table is empty. Run insert_customers() first.';
    END IF;

    FOR i IN 1..p_rows LOOP
        INSERT INTO Orders (customer_id, order_date, total_amount)
        VALUES (
            v_customer_ids[1 + floor(random() * array_length(v_customer_ids, 1))::INT],
            v_dates[1 + floor(random() * array_length(v_dates, 1))::INT],
            v_totals[1 + floor(random() * array_length(v_totals, 1))::INT]
        );
    END LOOP;

    RAISE NOTICE 'Inserted % rows into Orders', p_rows;
END;
$$;


-- =================================================================
-- 5. Order_details
-- =================================================================
CREATE OR REPLACE FUNCTION insert_order_details(p_rows INTEGER)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_order_ids   BIGINT[];
    v_product_ids INTEGER[];
    v_quantities  SMALLINT[] := ARRAY[1, 1, 2, 3, 4, 5, 10]::SMALLINT[];
    v_product_id  INTEGER;
    v_unit_price  NUMERIC(10, 2);
    i INTEGER;
BEGIN
    SELECT array_agg(order_id)   INTO v_order_ids   FROM Orders;
    SELECT array_agg(product_id) INTO v_product_ids FROM Product;

    IF v_order_ids IS NULL THEN
        RAISE EXCEPTION 'Orders table is empty. Run insert_orders() first.';
    END IF;
    IF v_product_ids IS NULL THEN
        RAISE EXCEPTION 'Product table is empty. Run insert_products() first.';
    END IF;

    FOR i IN 1..p_rows LOOP
        v_product_id := v_product_ids[1 + floor(random() * array_length(v_product_ids, 1))::INT];

        -- unit_price must match Product.price, so read it instead of using a random list
        SELECT price INTO v_unit_price FROM Product WHERE product_id = v_product_id;

        INSERT INTO Order_details (order_id, product_id, quantity, unit_price)
        VALUES (
            v_order_ids[1 + floor(random() * array_length(v_order_ids, 1))::INT],
            v_product_id,
            v_quantities[1 + floor(random() * array_length(v_quantities, 1))::INT],
            v_unit_price
        );
    END LOOP;

    RAISE NOTICE 'Inserted % rows into Order_details', p_rows;
END;
$$;


-- =================================================================
-- USAGE
-- =================================================================
-- SELECT insert_categories(10);
-- SELECT insert_products(50);
-- SELECT insert_customers(100);
-- SELECT insert_orders(200);
-- SELECT insert_order_details(500);


-- =================================================================
-- 6. Procedure: run everything atomically
-- =================================================================
CREATE OR REPLACE PROCEDURE seed_all_tables(
    p_categories    INTEGER DEFAULT 100,		-- 100
    p_products      INTEGER DEFAULT 10000,		-- 10K
    p_customers     INTEGER DEFAULT 100000,		-- 100K
    p_orders        INTEGER DEFAULT 100000,		-- 100K
    p_order_details INTEGER DEFAULT 500000		-- 500K
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- The BEGIN ... EXCEPTION block acts as a savepoint: if anything inside
    -- fails, every insert done so far in this block is rolled back.
    BEGIN
        PERFORM insert_categories(p_categories);
        PERFORM insert_products(p_products);
        PERFORM insert_customers(p_customers);
        PERFORM insert_orders(p_orders);
        PERFORM insert_order_details(p_order_details);

        RAISE NOTICE 'Seeding finished successfully';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE WARNING 'Seeding failed, all changes rolled back. Error: % (SQLSTATE %)',
                          SQLERRM, SQLSTATE;
            RAISE;  -- re-throw so the caller knows it failed
    END;
END;
$$;

-- USAGE
CALL seed_all_tables();                      -- defaults