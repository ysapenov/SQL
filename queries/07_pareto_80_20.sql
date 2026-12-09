-- Q: What share of products makes up 80% of revenue?
-- Techniques: cumulative distribution with SUM() OVER (ORDER BY), CUME_DIST()
with product_revenue as (
    select product_id, sum(quantity * unit_price) as revenue
    from order_items oi
    join orders o using (order_id)
    where o.status = 'completed'
    group by product_id
),
ranked as (
    select
        product_id,
        revenue,
        sum(revenue) over (order by revenue desc rows unbounded preceding) / sum(revenue) over () as cum_revenue_share,
        cume_dist() over (order by revenue desc) as cum_product_share
    from product_revenue
)
select
    count(*) filter (where cum_revenue_share <= 0.8)                        as products_for_80pct_revenue,
    count(*)                                                                 as total_products,
    round(100.0 * count(*) filter (where cum_revenue_share <= 0.8) / count(*), 1) as pct_of_products
from ranked;
