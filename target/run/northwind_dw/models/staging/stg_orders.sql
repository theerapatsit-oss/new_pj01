
  
  create view "northwind"."main_staging"."stg_orders__dbt_tmp" as (
    select
    'current' as source_system,
    id as order_id,
    employee_id,
    customer_id,
    strptime(nullif(order_date, ''), '%m/%d/%Y %H:%M:%S')::date as order_date,
    strptime(nullif(shipped_date, ''), '%m/%d/%Y %H:%M:%S')::date as shipped_date,
    shipper_id,
    ship_name,
    ship_address,
    ship_city,
    ship_state_province,
    ship_zip_postal_code,
    ship_country_region,
    shipping_fee,
    taxes,
    payment_type,
    strptime(nullif(paid_date, ''), '%m/%d/%Y %H:%M:%S')::date as paid_date,
    notes,
    tax_rate,
    tax_status_id,
    status_id as order_status_id
from "northwind"."raw"."orders"
  );
