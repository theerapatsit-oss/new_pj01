-- grain: 1 แถว = สินค้า 1 รายการในใบสั่งซื้อ 1 ใบ
with order_details as (
    select
        source_system,
        order_detail_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from {{ ref('stg_order_details') }}

    union all

    select
        'legacy' as source_system,
        order_detail_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from {{ ref('stg_legacy_order_details') }}
),
orders as (
    select *
    from {{ ref('stg_orders') }}

    union all

    select *
    from {{ ref('stg_legacy_orders') }}
)
select
    cast(strftime(o.order_date, '%Y%m%d') as integer) as order_date_key,
    dc.customer_key,
    de.employee_key,
    dp.product_key,
    coalesce(ds.shipper_key, 0) as shipper_key,
    od.source_system,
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
    on od.source_system = o.source_system
    and od.order_id = o.order_id
join {{ ref('dim_customer') }} as dc
    on o.customer_id = dc.customer_id
join {{ ref('dim_employee') }} as de
    on o.employee_id = de.employee_id
join {{ ref('dim_product') }} as dp
    on od.product_id = dp.product_id
left join {{ ref('dim_shipper') }} as ds
    on o.shipper_id = ds.shipper_id
