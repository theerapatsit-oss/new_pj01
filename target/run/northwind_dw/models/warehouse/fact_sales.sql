
    

    create  table
      "northwind"."main_warehouse"."fact_sales__dbt_tmp"
  
    
    as (
      with orders as (
    select
        source_system,
        order_id,
        customer_id,
        employee_id,
        order_date,
        shipped_date,
        paid_date,
        shipper_id
    from "northwind"."main_staging"."stg_orders"

    union all

    select
        source_system,
        order_id,
        customer_id,
        employee_id,
        order_date,
        shipped_date,
        paid_date,
        shipper_id
    from "northwind"."main_staging"."stg_legacy_orders"
),

order_details as (
    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from "northwind"."main_staging"."stg_order_details"

    union all

    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from "northwind"."main_staging"."stg_legacy_order_details"
)

select
    d.date_key as order_date_key,
    c.customer_key,
    e.employee_key,
    p.product_key,
    coalesce(s.shipper_key, 0) as shipper_key,
    o.source_system,
    o.order_id,
    od.quantity,
    od.unit_price,
    od.discount,
    od.quantity * od.unit_price * (1 - od.discount) as net_amount,
    od.status_id,
    od.date_allocated,
    od.purchase_order_id,
    od.inventory_id,
    o.shipped_date,
    o.paid_date,
    current_timestamp as insertion_timestamp
from order_details as od
join orders as o
    on o.source_system = od.source_system
   and o.order_id = od.order_id
join "northwind"."main_warehouse"."dim_date" as d
    on d.full_date = o.order_date
join "northwind"."main_warehouse"."dim_customer" as c
    on c.customer_id = o.customer_id
join "northwind"."main_warehouse"."dim_employee" as e
    on e.employee_id = o.employee_id
join "northwind"."main_warehouse"."dim_product" as p
    on p.product_id = od.product_id
left join "northwind"."main_warehouse"."dim_shipper" as s
    on s.shipper_id = coalesce(o.shipper_id, 0)
    );
    
  