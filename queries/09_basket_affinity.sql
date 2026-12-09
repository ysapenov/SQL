-- Q: Which category pairs are bought together most often, and with what lift?
-- Techniques: self-join on order, support / confidence / lift
with order_cats as (
    select distinct oi.order_id, p.category
    from order_items oi
    join products p using (product_id)
),
n as (select count(distinct order_id) as total_orders from order_cats),
pairs as (
    select a.category as cat_a, b.category as cat_b, count(*) as together
    from order_cats a
    join order_cats b on a.order_id = b.order_id and a.category < b.category
    group by all
),
singles as (
    select category, count(*) as orders_with_cat from order_cats group by category
)
select
    p.cat_a, p.cat_b, p.together,
    round(p.together * 1.0 / n.total_orders, 4)                                         as support,
    round(p.together * 1.0 / sa.orders_with_cat, 3)                                     as confidence_a_to_b,
    round((p.together * 1.0 / n.total_orders)
          / ((sa.orders_with_cat * 1.0 / n.total_orders) * (sb.orders_with_cat * 1.0 / n.total_orders)), 3) as lift
from pairs p
cross join n
join singles sa on sa.category = p.cat_a
join singles sb on sb.category = p.cat_b
order by lift desc;
