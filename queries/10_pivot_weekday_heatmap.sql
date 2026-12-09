-- Q: Average net sales by store and day of week (a heatmap-ready pivot).
-- Techniques: DuckDB PIVOT, ordered day names
with daily as (
    select s.store_name, dayname(o.order_date) as weekday, o.order_date,
           sum(oi.quantity * oi.unit_price) as net_sales
    from orders o
    join order_items oi using (order_id)
    join stores s using (store_id)
    where o.status = 'completed'
    group by all
)
pivot (select store_name, weekday, round(net_sales, 0) as net_sales from daily)
on weekday in ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')
using round(avg(net_sales), 0)
order by store_name;
