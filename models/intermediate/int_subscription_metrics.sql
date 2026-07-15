{{
  config(
    materialized='incremental',
    unique_key='subscription_id',
    schema='intermediate'
  )
}}

with stg_subs as (
  select * from {{ ref('stg_subscriptions') }}


  {% if is_incremental() %}
    where subscription_start_date >= (
      select max(subscription_start_date)
      from {{ this }}
    )
  {% endif %}
),

enriched as (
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
      when status = 'active' and (trial_end_date is null or trial_end_date < current_date)
      then true
      else false
    end as is_active_subscription,
    monthly_value as mrr_contribution
  from stg_subs
)

select * from enriched
