-- Q: Segment customers by Recency, Frequency and Monetary value.
-- Techniques: NTILE() quintiles, CASE-based segment rules, aggregate of a segmented set
with base as (
    select
        o.customer_id,
        date_diff('day', max(o.order_date), (select max(order_date) from orders)) as recency_days,
        count(distinct o.order_id)            as frequency,
        sum(oi.quantity * oi.unit_price)      as monetary
    from orders o
    join order_items oi using (order_id)
    where o.status = 'completed'
    group by o.customer_id
),
scored as (
    select *,
        ntile(5) over (order by recency_days desc) as r,
        ntile(5) over (order by frequency)         as f,
        ntile(5) over (order by monetary)          as m
    from base
),
segmented as (
    select *,
        case
            when r >= 4 and f >= 4 and m >= 4 then 'Champions'
            when r >= 3 and f >= 3             then 'Loyal'
            when r >= 4 and f <= 2             then 'New / promising'
            when r <= 2 and f >= 3             then 'At risk'
            when r <= 2 and f <= 2             then 'Hibernating'
            else 'Needs attention'
        end as segment
    from scored
)
select
    segment,
    count(*)                         as customers,
    round(avg(recency_days), 0)      as avg_recency_days,
    round(avg(frequency), 1)         as avg_orders,
    round(avg(monetary), 0)          as avg_revenue,
    round(100.0 * sum(monetary) / sum(sum(monetary)) over (), 1) as pct_of_revenue
from segmented
group by segment
order by avg_revenue desc;
