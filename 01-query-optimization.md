# Query Optimization

- in this section, I'll review queries before & after showing how can we optimize them for better results.

## Notes

- schema volume
  - categories: 100
  - product: 10k
  - customer: 100k
  - orders: 100k
  - order_details: 500k

> check the query_optimization.sql script to see the queries

- category **names** are **not unique** (the seed script picks a random name from a list), use **ids**

- in postgreSQL, `truncate table X` doesn't restart the PK sequence, use the following script to clear tables

```sql
TRUNCATE category RESTART IDENTITY CASCADE;
TRUNCATE product RESTART IDENTITY CASCADE;
TRUNCATE orders RESTART IDENTITY CASCADE;
TRUNCATE order_details RESTART IDENTITY CASCADE;
TRUNCATE customer RESTART IDENTITY CASCADE;
```

- the same query maybe executed using different plans depending on the **cache**, and other factors

## Queries

- Get the total no. of products in each category

> `count(*)` counts NULLs, so categories with **no products** will count of 1. to fix count specific column

![Get the total no. of products in each category](./images/count_products_per_category_opt.png)

---

- Find the top customers by total spending

> `ORDER BY SUM(total) DESC` with `LEFT JOIN` will put NULLs first (default), make sure to avoid NULLs first

![Find the top customers by total spending](./images/top_paying_customers.png)

---

- Get the last 1000 order with customer information

![Get the last 1000 order](./images/last_1000_order.png)

---

- Get low stock products (qty < 10)

![Get low stock products](./images/low_stock_products.png)

---

- Get revenue of each product category

![Get revenue of each product category](./images/categories_revenue.png)
