# dbt + Snowflake Analytics Engineering

![CI](https://github.com/rodrigo9541/dbt-snowflake-analytics/actions/workflows/ci.yml/badge.svg)
![dbt](https://img.shields.io/badge/dbt-1.x-FF694B?logo=dbt&logoColor=white)
![Snowflake](https://img.shields.io/badge/Snowflake-prod-29B5E8?logo=snowflake&logoColor=white)
![DuckDB](https://img.shields.io/badge/DuckDB-CI-FFF000)
![tests](https://img.shields.io/badge/dbt%20build-18%20nodes%20pass-success)

An analytics-engineering project built the way I like it: **dbt** models and tests that run on **Snowflake** in production, but whose **entire `dbt build`** (models, seeds and every data test) runs on **DuckDB** in CI - no warehouse, no credentials, green in seconds. Same SQL, same tests, both engines.

## Lineage

```mermaid
flowchart LR
    s1[(seed: raw_orders)] --> stg_o[stg_orders<br/>view - to_usd macro]
    s2[(seed: raw_customers)] --> stg_c[stg_customers<br/>view]
    stg_o --> fct[fct_orders<br/>table]
    stg_c --> dim[dim_customers<br/>table]
    fct --> dim
    dim --> bi[BI / Looker]
```

## What's here

| Layer | Files | Notes |
|---|---|---|
| Staging | `models/staging/stg_*.sql` | Clean + type; `stg_orders` converts to USD via the macro |
| Marts | `models/marts/fct_orders.sql`, `dim_customers.sql` | Revenue-only fact; customer dim with lifetime metrics |
| Macro | `macros/to_usd.sql` | **One** FX source of truth; unknown currency -> NULL (caught by tests) |
| Tests | `_staging.yml`, `_marts.yml`, `tests/` | `unique`, `not_null`, `relationships`, plus a singular "no negative revenue" test |
| Seeds | `seeds/*.csv` | Sample raw data so `dbt build` is fully self-contained |

## Why it's built this way

- **Test in CI the way you run in prod.** `profiles.yml` has two targets on one profile: `snowflake` (prod, all secrets from env vars - never in the file) and `duckdb` (CI). `dbt build --target duckdb` creates the models, loads the seeds and runs **all 18 nodes** including every data test.
- **FX logic lives in one macro.** `to_usd()` is the single place currency conversion is defined, so no two analysts hardcode different rates. An unknown currency becomes `NULL` and the `not_null` test fails loudly instead of silently shipping a wrong number.
- **`dim_customers` uses a `LEFT JOIN`** so a customer with no orders still appears with `0` revenue, not missing - enforced by the `not_null` test and the singular negative-revenue test.

## Run it

```bash
pip install dbt-duckdb
DBT_PROFILES_DIR=. dbt build --target duckdb   # models + seeds + all tests

# production
export SNOWFLAKE_ACCOUNT=... SNOWFLAKE_USER=... SNOWFLAKE_PASSWORD=...
DBT_PROFILES_DIR=. dbt build --target snowflake
```

CI output: `PASS=18 WARN=0 ERROR=0` - 4 models, 2 seeds, 12 data tests.
