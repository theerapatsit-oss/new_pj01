create view "staging"."stg_suppliers" as (
select
id as supplier_id,
company as supplier_company,
city,
state_province,
country_region
from "northwind"."raw"."suppliers"
);