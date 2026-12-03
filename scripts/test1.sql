WITH order_details AS (
    SELECT source_system, order_id
    FROM main_staging.stg_order_details

    UNION ALL

    SELECT 'legacy' AS source_system, order_id
    FROM main_staging.stg_legacy_order_details
),
orders AS (
    SELECT source_system, order_id
    FROM main_staging.stg_orders

    UNION ALL

    SELECT source_system, order_id
    FROM main_staging.stg_legacy_orders
)
SELECT COUNT(*) AS n
FROM order_details od
JOIN orders o
    ON od.order_id = o.order_id;