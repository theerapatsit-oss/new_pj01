
  
  create view "northwind"."main_staging"."stg_legacy_order_details__dbt_tmp" as (
    select
    id as order_detail_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount,
    status_id,
    date_allocated,
    purchase_order_id,
    inventory_id
from "northwind"."raw"."legacy_order_details"
  );
