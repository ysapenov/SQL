-- Q: Keep only the latest version of each record from a feed that sends duplicates.
-- Techniques: ROW_NUMBER() dedup with QUALIFY, simulated late-arriving updates
with feed as (
    -- Simulate a CDC feed: every order arrives once, and returns arrive again with a later load time.
    select order_id, status, order_date as loaded_at from orders
    union all
    select order_id, 'completed' as status, order_date - 1 as loaded_at from orders where status = 'returned'
)
select
    count(*)                       as rows_in_feed,
    count(distinct order_id)       as distinct_orders,
    (select count(*) from (
        select * from feed
        qualify row_number() over (partition by order_id order by loaded_at desc) = 1
    ))                             as rows_after_dedup
from feed;
