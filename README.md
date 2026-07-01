# Operational Data Hub

> **Why this exists.** Your data warehouse is the source of truth, but you can't hand app teams a direct connection to it — there's no caching, no access control, no audit, and every team ends up hand-rolling raw SQL that hammers your compute bill. This template puts a governed API in front of the warehouse: validated queries, cached results, a shared-secret gate, and a full audit log of who asked for what. App and product teams consume clean, fast, permissioned data through one endpoint — and your data team stops being a human query proxy.

A self-contained **full-app template** for Xano: a XanoScript backend plus a single-file HTML dashboard, sitting in front of **Snowflake**. Every response comes back as one normalized envelope — `{ success, data, metadata: { request_id, source, cache_status }, errors }` — so callers never touch raw SQL or raw Snowflake JSON.

> **Archetype:** Full App template. Built on the [`snowflake-orchestration-layer`](https://github.com/xano-community/snowflake-orchestration-layer) module. Verified end to end against a real Snowflake account during the build (see [Tests](#tests)).

## What's inside

- **`backend/`** — the Xano workspace export: 3 operational tables (cache + two audit logs), 11 functions (validation, auth, cache, audit, and the three Snowflake query wrappers), and the `OperationalDataHub` API group.
- **`frontend/index.html`** — a single-file dashboard (vanilla JS, no build step): revenue-by-month with a live cache badge, customer search, and customer profile.
- **`snowflake/seed.sql`** — creates and populates the demo `CUSTOMERS` and `ORDERS` objects so the hub has real data to serve.
- **`multidoc/operational-data-hub.xs`** — the whole backend as one `---`-joined XanoScript bundle.

## How it works

Every request flows through the same governed pipeline before Snowflake is ever touched:

1. **Auth** — a shared-secret check (`API_AUTH_SECRET`). Leave it unset to run open (demo mode); set it to require callers to pass a matching `api_secret`.
2. **Validation** — inputs are validated (status enum, date formats, paging bounds). A bad request is rejected *before* Snowflake and logged.
3. **Cache** — `GET /metrics/revenue-summary` is served from a 15-minute read-through cache. A warm window returns `cache_status: "hit"` without querying Snowflake.
4. **Query** — on a cache miss, the SQL API v2 is called with **parameter-bound** SQL (no string interpolation), results are reshaped into column-keyed objects, and the result is cached.
5. **Audit** — successful queries are written to `query_audit_logs`; failed/invalid/denied requests to `api_request_logs`. Every response carries a `request_id`.

## Snowflake setup

1. **Run the seed.** Execute [`snowflake/seed.sql`](snowflake/seed.sql) in a Snowsight worksheet (or SnowSQL). It creates `XANO_DEMO.PUBLIC.CUSTOMERS` and `XANO_DEMO.PUBLIC.ORDERS` and inserts demo rows spanning six months and three customer statuses.
2. **Create a Programmatic Access Token (PAT)** for a user, and put it in `SNOWFLAKE_PASSWORD`. A PAT is required (the API authenticates with `X-Snowflake-Authorization-Token-Type: PROGRAMMATIC_ACCESS_TOKEN`), **not** your login password.
3. **Attach a network policy.** A PAT will not authenticate until the account or user has a network policy — without one, every call fails with Snowflake error `390432`:
   ```sql
   CREATE NETWORK POLICY IF NOT EXISTS demo_app_network_policy ALLOWED_IP_LIST = ('0.0.0.0/0');
   ALTER ACCOUNT SET NETWORK_POLICY = demo_app_network_policy;
   ```
   (`0.0.0.0/0` is fine for a trial; tighten it for anything real.)
4. **Set the environment variables** (below) in your Xano workspace, then push the backend.

## Data model (Xano side)

The template stores no business data in Xano — Snowflake stays the source of truth. These three tables are pure infrastructure:

| Table | Purpose |
| --- | --- |
| `cached_query_results` | Read-through cache for revenue summaries (`cache_key`, `response_json`, `expires_at`). |
| `query_audit_logs` | One row per **successful** Snowflake query (request id, query name, row count). |
| `api_request_logs` | One row per **failed/denied/invalid** request (request id, endpoint, status, error). |

It queries two Snowflake objects (created by `seed.sql`): `CUSTOMERS(CUSTOMER_ID, NAME, EMAIL, STATUS, PHONE, CREATED_AT)` and `ORDERS(ORDER_DATE, AMOUNT, …)`.

## API (group `OperationalDataHub`)

All endpoints return the normalized envelope. Numeric columns (`ORDER_COUNT`, `TOTAL_REVENUE`) arrive as strings from Snowflake; the frontend casts them.

| Method | Path | Description |
| --- | --- | --- |
| `GET` | `/customers/search` | Customers by `status` (active\|inactive\|prospect) with `page` / `page_size`. |
| `GET` | `/customers/{customer_id}/profile` | One customer's full profile. |
| `GET` | `/metrics/revenue-summary` | Revenue grouped by month between `start_date` and `end_date` (cached). |

### Environment variables

| Variable | Required | Purpose |
| --- | --- | --- |
| `SNOWFLAKE_ACCOUNT` | Yes | Account identifier — the `<…>` in `https://<…>.snowflakecomputing.com`. |
| `SNOWFLAKE_PASSWORD` | Yes | A Programmatic Access Token (PAT). |
| `SNOWFLAKE_USERNAME` | Yes | Snowflake username (sent in the request User-Agent). |
| `SNOWFLAKE_DATABASE` | Yes | e.g. `XANO_DEMO`. |
| `SNOWFLAKE_SCHEMA` | Yes | e.g. `PUBLIC`. |
| `SNOWFLAKE_WAREHOUSE` | Yes | e.g. `COMPUTE_WH`. |
| `SNOWFLAKE_ROLE` | Yes | e.g. `ACCOUNTADMIN`. |
| `API_AUTH_SECRET` | No | If set, callers must pass a matching `api_secret`. Unset = open (demo). |

> The backend ships with these keys declared and **empty** in `backend/workspace/operational_data_hub.xs`. Fill them in there (or in the Xano UI) — no secret is committed to this repo.

## Install

```sh
git clone https://github.com/xano-community/operational-data-hub.git
cd operational-data-hub
# 1) seed Snowflake: run snowflake/seed.sql in Snowsight
# 2) set the SNOWFLAKE_* env vars, then push:
xano workspace push -d ./backend -w <your-workspace-id>
```

## Run the frontend

Open `frontend/index.html`, click **API URL**, and paste your **OperationalDataHub** API group base URL. Run the revenue panel twice to watch `cache miss → hit`, then search customers and click one to load its profile.

## Tests

- **Unit** (`xano unit_test run_all`) — validators, the envelope builder, cache get/put, and the three query wrappers' row-reshaping against the documented Snowflake SQL API response shape (mocked).
- **Workflow** (`xano workflow_test run_all`) — credential-free outcome tests: a cache **hit** served without touching Snowflake, and a validation failure that short-circuits and is audited. These pass out of the box with no credentials.
- **Live verification (during build)** — the full Xano→Snowflake round trip was run against a real Snowflake trial account, seeded with `snowflake/seed.sql`: customer search, profile, and the revenue rollup all returned correct data, and the read-through cache was confirmed (`miss` then `hit`). To reproduce against your own account, seed Snowflake, set the env vars, and hit the three endpoints.
