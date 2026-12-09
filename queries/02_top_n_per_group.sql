-- Q: What are the top 3 products by net revenue in each category?
-- Techniques: DENSE_RANK() OVER, QUALIFY, share of total via window SUM
select
    p.category,
    p.product_name,
    round(sum(oi.quantity * oi.unit_price), 2) as revenue,
    round(100 * sum(oi.quantity * oi.unit_price)
          / sum(sum(oi.quantity * oi.unit_price)) over (partition by p.category), 1) as pct_of_category,
    dense_rank() over (partition by p.category order by sum(oi.quantity * oi.unit_price) desc) as rnk
from order_items oi
join orders o   using (order_id)
join products p using (product_id)
where o.status = 'completed'
group by p.category, p.product_name
qualify rnk <= 3
order by category, rnk;
