
  
  create view "northwind"."main_staging"."stg_legacy_order_details__dbt_tmp" as (
    select
    'legacy' as source_system,
    id as order_detail_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    cast(discount as decimal(10, 4)) as discount,
    status_id,
    try_cast(nullif(date_allocated, '') as date) as date_allocated,
    try_cast(nullif(purchase_order_id, '') as bigint) as purchase_order_id,
    try_cast(nullif(inventory_id, '') as bigint) as inventory_id
from "northwind"."raw"."legacy_order_details"
  );
