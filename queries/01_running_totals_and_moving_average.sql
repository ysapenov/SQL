-- Q: For each store, what are daily net sales, the month-to-date running total,
--    and the 7-day moving average?
-- Techniques: CTE, SUM() OVER with PARTITION + frame, AVG() OVER ROWS BETWEEN
with daily as (
    select o.store_id, o.order_date, sum(oi.quantity * oi.unit_price) as net_sales
    from orders o
    join order_items oi using (order_id)
    where o.status = 'completed'
    group by all
)
select
    store_id,
    order_date,
    round(net_sales, 2) as net_sales,
    round(sum(net_sales) over (
        partition by store_id, date_trunc('month', order_date)
        order by order_date
    ), 2) as mtd_net_sales,
    round(avg(net_sales) over (
        partition by store_id order by order_date
        rows between 6 preceding and current row
    ), 2) as net_sales_7d_avg
from daily
order by store_id, order_date;
