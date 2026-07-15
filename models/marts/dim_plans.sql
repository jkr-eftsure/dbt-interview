{{
  config(
    materialized='table',
    schema='marts'
  )
}}

with source as (
  select * from {{ ref('plans') }}
),

renamed as (
  select
    plan_type,
    plan_name,
    base_monthly_price,
    billing_frequency
  from source
)

select * from renamed
