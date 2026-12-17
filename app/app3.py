from pathlib import Path

import duckdb
import pandas as pd
import streamlit as st

st.markdown(
    '<h1>Hello World! This is my first streamlit app (<span style="color: red;">theerapat 683020576-9</span>)</h1>',
    unsafe_allow_html=True,
)


st.set_page_config(page_title="คลังข้อมูล Northwind", layout="wide")

DB_PATH = Path(__file__).resolve().parents[1] / "northwind.duckdb"


def query(sql: str) -> pd.DataFrame:
    with duckdb.connect(str(DB_PATH), read_only=True) as con:
        return con.execute(sql).fetchdf()


def quote_identifier(identifier: str) -> str:
    return '"' + identifier.replace('"', '""') + '"'


def load_table_inventory() -> pd.DataFrame:
    with duckdb.connect(str(DB_PATH), read_only=True) as con:
        tables = con.execute("""
            SELECT table_schema AS actual_schema,
                   table_name AS "table",
                   table_type AS type
            FROM information_schema.tables
            WHERE table_schema IN (
                'raw', 'staging', 'main_staging', 'warehouse', 'main_warehouse'
            )
              AND (
                  table_schema = 'raw'
                  OR table_schema = 'main_staging'
                  OR (
                      table_schema = 'staging'
                      AND NOT EXISTS (
                          SELECT 1 FROM information_schema.tables
                          WHERE table_schema = 'main_staging'
                      )
                  )
                  OR table_schema = 'main_warehouse'
                  OR (
                      table_schema = 'warehouse'
                      AND NOT EXISTS (
                          SELECT 1 FROM information_schema.tables
                          WHERE table_schema = 'main_warehouse'
                      )
                  )
              )
            ORDER BY table_schema, table_name
        """).fetchdf()

        column_counts = con.execute("""
            SELECT table_schema AS actual_schema,
                   table_name AS "table",
                   COUNT(*) AS columns
            FROM information_schema.columns
            WHERE table_schema IN (
                'raw', 'staging', 'main_staging', 'warehouse', 'main_warehouse'
            )
            GROUP BY table_schema, table_name
        """).fetchdf()
        tables = tables.merge(
            column_counts, on=["actual_schema", "table"], how="left"
        )
        tables["rows"] = [
            con.execute(
                f"SELECT COUNT(*) FROM {quote_identifier(row.actual_schema)}."
                f"{quote_identifier(row.table)}"
            ).fetchone()[0]
            for row in tables.itertuples(index=False)
        ]

    tables["schema"] = tables["actual_schema"].replace(
        {"main_staging": "staging", "main_warehouse": "warehouse"}
    )
    return (
        tables[["schema", "actual_schema", "table", "type", "rows", "columns"]]
        .sort_values(["schema", "table"])
        .reset_index(drop=True)
    )


def load_sales_by_year() -> pd.DataFrame:
    return query("""
        WITH sales AS (
            SELECT CAST(o.order_date AS DATE) AS order_date,
                   od.quantity * od.unit_price * (1 - od.discount) AS revenue
            FROM raw.legacy_order_details AS od
            JOIN raw.legacy_orders AS o ON o.id = od.order_id

            UNION ALL

            SELECT CAST(strptime(o.order_date, '%m/%d/%Y %H:%M:%S') AS DATE) AS order_date,
                   od.quantity * od.unit_price * (1 - od.discount / 100.0) AS revenue
            FROM raw.order_details AS od
            JOIN raw.orders AS o ON o.id = od.order_id
        )
        SELECT year(order_date) AS year, SUM(revenue) AS revenue
        FROM sales
        GROUP BY year(order_date)
        ORDER BY year
    """)


st.title("คลังข้อมูล Northwind")

overview_tab, data_tab, sales_tab = st.tabs(
    ["1. ตารางในคลัง", "2. ดูข้อมูลในตาราง", "3. สรุปยอดขาย"]
)

table_inventory = load_table_inventory()

with overview_tab:
    st.header("ตารางในคลังข้อมูล")
    metric_columns = st.columns(3)
    for column, schema in zip(metric_columns, ("raw", "staging", "warehouse")):
        count = int((table_inventory["schema"] == schema).sum())
        column.metric(f"schema {schema}", f"{count} ตาราง")

    st.dataframe(
        table_inventory[["schema", "table", "type", "rows", "columns"]],
        hide_index=True,
        height="content",
        width="stretch",
    )

with data_tab:
    st.header("ดูข้อมูลในตาราง")
    if table_inventory.empty:
        st.info("ไม่พบตารางในคลังข้อมูล")
    else:
        table_options = {
            f"{row.schema}.{row.table}": (row.actual_schema, row.table)
            for row in table_inventory.itertuples(index=False)
        }
        selected_table = st.selectbox("เลือกตาราง", list(table_options))
        limit = st.slider(
            "จำนวนแถวที่แสดง", min_value=5, max_value=100, value=10, step=5
        )
        actual_schema, table = table_options[selected_table]
        data = query(
            f"SELECT * FROM {quote_identifier(actual_schema)}."
            f"{quote_identifier(table)} LIMIT {limit}"
        )
        st.dataframe(data, hide_index=True, width="stretch")

with sales_tab:
    st.header("สรุปยอดขาย")
    sales_by_year = load_sales_by_year()
    total_revenue = sales_by_year["revenue"].sum()
    st.metric("ยอดขายรวม", f"{total_revenue:,.2f}")
    st.bar_chart(sales_by_year, x="year", y="revenue")
    st.dataframe(sales_by_year, hide_index=True, width="stretch")
