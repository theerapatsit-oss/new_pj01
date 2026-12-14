from pathlib import Path
import streamlit as st
import pandas as pd
import numpy as np


import duckdb
import streamlit as st

DB_PATH = Path(__file__).parent / "northwind.duckdb"

with duckdb.connect(str(DB_PATH), read_only=True) as con:
    tables = con.execute("""
        SELECT table_schema, table_name, table_type
        FROM information_schema.tables
        WHERE table_schema NOT IN ('information_schema', 'pg_catalog')
        ORDER BY table_schema, table_name
    """).fetchdf()

st.title("คลังข้อมูล Northwind")
st.write("เลือกตารางเพื่อดูข้อมูลจากคลังข้อมูล Northwind")
st.metric("จำนวนตาราง", len(tables))
st.dataframe(tables, hide_index=True)

names = [
    f"{row.table_schema}.{row.table_name}"
    for row in tables.itertuples(index=False)
]
selected = st.selectbox("เลือกตาราง", names)
limit = st.slider("จำนวนแถวที่แสดง", min_value=5, max_value=100, value=10, step=5)

schema, table = selected.split(".", 1)
with duckdb.connect(str(DB_PATH), read_only=True) as con:
    data = con.execute(
        f'SELECT * FROM "{schema}"."{table}" LIMIT {limit}'
    ).fetchdf()

st.dataframe(data, hide_index=True)
