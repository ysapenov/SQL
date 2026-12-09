-- Q: What is each customer's longest streak of consecutive weeks with a purchase?
-- Techniques: gaps-and-islands (week index minus ROW_NUMBER), nested aggregation
with weeks as (
    select distinct
        customer_id,
        date_diff('week', date '2025-01-06', date_trunc('week', order_date)) as week_idx
    from orders
    where status = 'completed'
),
islands as (
    select
        customer_id,
        week_idx,
        week_idx - row_number() over (partition by customer_id order by week_idx) as island_id
    from weeks
),
streaks as (
    select customer_id, island_id, count(*) as streak_weeks
    from islands
    group by all
)
select customer_id, max(streak_weeks) as longest_streak_weeks
from streaks
group by customer_id
order by longest_streak_weeks desc, customer_id
limit 10;
