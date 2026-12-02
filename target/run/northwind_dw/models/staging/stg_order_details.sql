
  
  create view "northwind"."main_staging"."stg_order_details__dbt_tmp" as (
    select
    'current' as source_system,
    id as order_detail_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    cast(discount as decimal(10, 4)) as discount,
    status_id,
    cast(nullif(date_allocated, '') as date) as date_allocated,
    purchase_order_id,
    inventory_id
from "northwind"."raw"."order_details"
order by order_detail_id
limit 9
  );
