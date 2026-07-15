{{
  config(
    materialized='table',
    schema='reporting'
  )
}}

with subscriptions as (
  select
    subscription_id,
    user_id,
    user_email,
    user_created_at,
    plan_type,
    status,
    monthly_value,
    mrr_contribution,
    subscription_start_date,
    subscription_end_date,
    trial_end_date,
    is_active_subscription,
    (select count(*)
     from {{ ref('fct_subscriptions') }} f2
     where f2.user_id = fct_subscriptions.user_id) as user_subscription_count
  from {{ ref('fct_subscriptions') }}
),

enriched as (
  select
    s.subscription_id,
    s.user_id,
    s.user_email,
    s.user_created_at,
    s.plan_type,
    p.plan_name,
    p.base_monthly_price,
    s.status,
    s.monthly_value as monthly_mrr,
    s.mrr_contribution,
    s.subscription_start_date,
    s.subscription_end_date,
    s.trial_end_date,
    s.is_active_subscription,
    s.user_subscription_count,
    current_timestamp as _loaded_at
  from subscriptions s
  left join {{ ref('dim_plans') }} p
)

select
  subscription_id,
  user_id,
  user_email,
  user_created_at,
  plan_type,
  plan_name,
  base_monthly_price,
  status,
  monthly_mrr,
  mrr_contribution,
  subscription_start_date,
  subscription_end_date,
  trial_end_date,
  case
    when status = 'active' and (trial_end_date is null or trial_end_date < current_date)
    then true
    else false
  end as is_active_subscription,
  user_subscription_count,
  _loaded_at
from enriched
where status = 'active'
