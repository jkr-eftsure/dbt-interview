{{
  config(
    materialized='table',
    schema='marts'
  )
}}

with subscriptions as (
  select * from analytics.int_subscription_metrics
),

fact as (
  select
    subscription_id,
    user_id,
    plan_type,
    status,
    monthly_value,
    subscription_start_date,
    subscription_end_date,
    trial_end_date,
    user_email,
    user_created_at,
    case
      when status = 'active' and (trial_end_date = null or trial_end_date < current_date)
      then true
      else false
    end as is_active_subscription,
    monthly_value as mrr_contribution
  from subscriptions
)

select * from fact
