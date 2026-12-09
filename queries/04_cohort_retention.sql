-- Q: Of the customers who first bought in a given month, what share came back
--    in each following month?
-- Techniques: first-touch cohort with MIN() OVER, DATE_DIFF, conditional pivot
with customer_months as (
    select distinct customer_id, date_trunc('month', order_date) as order_month
    from orders
    where status = 'completed'
),
cohorts as (
    select
        customer_id,
        order_month,
        min(order_month) over (partition by customer_id) as cohort_month
    from customer_months
),
activity as (
    select cohort_month, date_diff('month', cohort_month, order_month) as month_number, count(*) as customers
    from cohorts
    group by all
)
select
    strftime(cohort_month, '%Y-%m') as cohort,
    max(case when month_number = 0 then customers end) as cohort_size,
    round(100.0 * max(case when month_number = 1 then customers end) / max(case when month_number = 0 then customers end), 1) as m1_pct,
    round(100.0 * max(case when month_number = 2 then customers end) / max(case when month_number = 0 then customers end), 1) as m2_pct,
    round(100.0 * max(case when month_number = 3 then customers end) / max(case when month_number = 0 then customers end), 1) as m3_pct
from activity
group by cohort_month
order by cohort_month;
