# new_pj01

## Run dbt

This project keeps `profiles.yml` in `ref/`, so pass that directory when
running dbt commands:

```bash
.venv/bin/dbt debug --profiles-dir ref
.venv/bin/dbt run --profiles-dir ref
```

Without `--profiles-dir ref`, dbt looks for `~/.dbt/profiles.yml` and reports
that the profile is missing.

Query the built supplier model:

```bash
python scripts/query.py "SELECT * FROM staging.stg_suppliers"
```
