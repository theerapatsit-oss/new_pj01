select
    cast(split_part(supplier_ids, ';', 1) as integer) as supplier_id,
    id as product_id,
    product_code,
    product_name,
    description,
    standard_cost,
    list_price,
    reorder_level,
    target_level,
    quantity_per_unit,
    cast(discontinued as boolean) as discontinued,
    minimum_reorder_quantity,
    case
        when category = 'Dairy `dl_northwind`.`products`' then 'Dairy products'
        else category
    end as category,
    attachments
from {{ source('raw', 'products') }}


select
    id as employee_id,
    company,
    last_name,
    first_name,
    email_address,
    job_title,
    business_phone,
    home_phone,
    mobile_phone,
    fax_number,
    address,
    city,
    state_province,
    zip_postal_code,
    country_region,
    web_page,
    notes,
    attachments
from {{ source('raw', 'employees') }}