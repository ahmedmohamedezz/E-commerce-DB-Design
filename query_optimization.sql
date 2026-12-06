-- ===============================================
-- Get the total no. of products in each category
-- ===============================================
explain analyze
select c.category_id, c.category_name, count(p.product_id) as products_in_category
from category c left join product p
	on c.category_id = p.category_id
group by c.category_id, c.category_name;

-- create index
CREATE INDEX idx_category_id ON product (category_id);

explain analyze
SELECT
    c.category_id,
    c.category_name,
    COALESCE(p_counts.cnt, 0) AS products_in_category
FROM category AS c
LEFT JOIN (
    SELECT category_id, COUNT(*) AS cnt
    FROM product
    GROUP BY category_id
) AS p_counts
    ON p_counts.category_id = c.category_id;



-- =========================================
-- Find the top customers by total spending
-- =========================================
explain analyze
select c.customer_id, 
	c.first_name || ' ' || c.last_name as customer_name,
	sum(o.total_amount) as total_spending
from customer c join orders o
	on c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
order by total_spending desc
limit 20;

-- create index
CREATE INDEX idx_customer_id ON orders (customer_id);


explain analyze
select c.customer_id, 
	c.first_name || ' ' || c.last_name as customer_name,
	cus_orders.total_amount as total_spending
from customer c join (
	select customer_id, sum(total_amount) as total_amount
	from orders
	group by customer_id
) cus_orders
on cus_orders.customer_id = c.customer_id
order by total_spending desc
limit 20;



-- ==================================================
-- Get the last 1000 order with customer information
-- ==================================================
explain analyze
select
    c.customer_id,
    c.first_name,
    c.last_name,
    o.total_amount,
    o.order_date
from orders o
join customer c
    on c.customer_id = o.customer_id
order by o.order_date desc
LIMIT 1000;

-- re-run the prev query after creating the index
CREATE INDEX idx_orders_order_date_desc ON orders (order_date DESC);


-- ==================================
-- Get low stock products (qty < 10)
-- ==================================
explain analyze
select 
	product_id, 
	name, 
	stock_quantity
from product
where stock_quantity < 10
order by stock_quantity;

-- re-run the prev query after creating the index
create index idx_product_stock_quantity on product(stock_quantity);


-- =====================================
-- Get revenue of each product category
-- =====================================
explain analyze
select 
	c.category_id, 
	c.category_name, 
	sum(od.unit_price * od.quantity) as category_total
from category c
	join order_details od on od.category_id = c.category_id
group by c.category_id, c.category_name
order by category_total desc;

-- re-run the prev query after creating the index
create index idx_product_category_id on product(category_id);
create index idx_order_details_product_id on order_details(product_id);

alter table order_details
add column category_id integer;

update order_details as od
set category_id = (select category_id from product where product_id = od.product_id);