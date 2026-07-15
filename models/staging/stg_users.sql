{{
  config(
    materialized='table',
    schema='staging'
  )
}}
select
  user_id,
  email,
  created_at as create_time,
  active,
  current_timestamp as _loaded_at
from {{ source('raw', 'users') }}
