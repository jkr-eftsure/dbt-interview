{{
  config(
    materialized='view',
    schema='staging'
  )
}}
select
  s.subscription_id,
  s.user_id,
  u.email as user_email,
  u.create_time as user_created_at,
  s.plan_type,
  s.status,
  s.monthly_value,
  s.subscription_start_date,
  s.subscription_end_date,
  s.trial_end_date,
  current_timestamp as _loaded_at
from raw.subscriptions s
left join {{ ref('stg_users') }} u
  on s.user_id = u.user_id
