-- Q: How do monthly net sales by channel change month over month?
-- Techniques: LAG(), percentage change, NULLIF for divide-by-zero safety
with monthly as (
    select
        s.channel,
        date_trunc('month', o.order_date) as month,
        sum(oi.quantity * oi.unit_price)  as net_sales
    from orders o
    join order_items oi using (order_id)
    join stores s using (store_id)
    where o.status = 'completed'
    group by all
)
select
    channel,
    strftime(month, '%Y-%m') as month,
    round(net_sales, 0) as net_sales,
    round(100 * (net_sales / nullif(lag(net_sales) over (partition by channel order by month), 0) - 1), 1) as mom_pct
from monthly
order by channel, month;
