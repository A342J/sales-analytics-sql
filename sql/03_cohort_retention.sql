-- Monthly cohort retention: share of each signup cohort that orders again N months later.
with first_order as (
    select customer_id, min(order_month) as cohort_month
    from sales group by 1
),
activity as (
    select distinct s.customer_id, f.cohort_month,
           datediff('month', f.cohort_month, s.order_month) as month_number
    from sales s join first_order f using (customer_id)
),
cohort_size as (
    select cohort_month, count(*) as customers from first_order group by 1
)
select a.cohort_month,
       c.customers                                                    as cohort_customers,
       a.month_number,
       count(*)                                                       as active_customers,
       round(100.0 * count(*) / c.customers, 1)                       as retention_pct
from activity a join cohort_size c using (cohort_month)
where a.month_number between 0 and 6
group by 1, 2, 3
order by 1, 3;
