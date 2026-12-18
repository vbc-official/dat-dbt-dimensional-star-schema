---
name: dat-dbt-dimensional-star-schema
description: >-
  Use when: Structuring raw warehouse tables (Fivetran/Airbyte/raw events) into clean BI-ready fact and dimension models. Designs clean Kimball-style fact and dimension tables in dbt with layered staging/mart architecture, surrogate keys, incremental strategies, and automated schema/data tests. Produces: Layered dbt model architecture diagram/list (stg_, int_, dim_, fct_). | Kích hoạt khi cần: Mô hình hóa bảng Fact và Dimension theo Star Schema với dbt Tests - Thiết kế bảng Fact và Dimension chuẩn Kimball trong dbt theo kiến trúc phân lớp staging/mart, dùng surrogate key, chiến lược incremental và kiểm thử schema/dữ liệu tự động..
---

# Dimensional Fact and Dimension Modeling with dbt Tests (Mô hình hóa bảng Fact và Dimension theo Star Schema với dbt Tests)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Data Analytics & Spreadsheets | **Repository:** `vbc-official/dat-dbt-dimensional-star-schema`
> **VI Summary:** Thiết kế bảng Fact và Dimension chuẩn Kimball trong dbt theo kiến trúc phân lớp staging/mart, dùng surrogate key, chiến lược incremental và kiểm thử schema/dữ liệu tự động.

## 1. When to Use / Khi nào kích hoạt
- Structuring raw warehouse tables (Fivetran/Airbyte/raw events) into clean BI-ready fact and dimension models.
- Fixing slow, duplicated SQL queries by centralizing business logic in tested dbt marts.
- Adding automated dbt tests (unique, not_null, relationships, accepted_values) to prevent silent pipeline corruption.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Enforce strict 3-layer separation: Staging (1:1 cleaning/renaming), Intermediate (joins/business logic), Marts (fct_ and dim_ tables).
- Every fact table must declare an explicit, immutable grain and a unique primary key (using surrogate keys when composite).
- Test every primary key for unique + not_null and every foreign key for referential integrity.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Raw Source Tables** | Source schemas, primary keys, update frequency, and soft-delete/CDC behavior. |
| **Target Warehouse** | Snowflake, BigQuery, Postgres, DuckDB, or Databricks. |
| **Core Business Entities** | Facts (orders, events, payments) and dimensions (customers, products, dates). |
| **SLA & Volume** | Data volume and freshness requirements to decide view vs table vs incremental. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Build Staging Layer (stg_)
  - Create one staging model per raw source table: cast types, standardize timestamps to UTC, rename columns to snake_case.
  - Keep staging models lightweight (views) with zero cross-table joins.

### Step 2: Design Dimension Tables (dim_)
  - Define conformable dimensions (dim_customers, dim_products, dim_date) with one row per entity.
  - Generate deterministic surrogate keys (e.g., dbt_utils.generate_surrogate_key) and handle SCD Type 1 or Type 2 history.

### Step 3: Design Fact Tables (fct_)
  - Declare the exact grain of each fact table (e.g., one row per order_item_id) and include foreign keys to dimensions.
  - For large append/update tables, configure incremental materialization with unique_key and lookback window for late-arriving data.

### Step 4: Add Comprehensive dbt Tests
  - Configure schema.yml with not_null and unique on all primary keys, accepted_values on status/type columns, and relationships on foreign keys.
  - Add singular or dbt-expectations tests for business invariants (e.g., net_amount >= 0, created_at <= updated_at).

### Step 5: Document and Verify Lineage
  - Write clear model and column descriptions in schema.yml for dbt docs.
  - Run dbt build (or compile + test plan) to verify DAG execution order and zero test failures.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Naming Convention: stg_<source>__<entity>, int_<entity>_<verb>, dim_<entity>, fct_<process>.
- Incremental Safety: always include a 2-3 day lookback filter on updated_at when source events can arrive late.
- Zero-Join BI Rule: BI tools should query mart fct_/dim_ tables directly without joining raw staging tables.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Putting complex multi-table joins inside staging models, breaking DAG modularity.
- [!] Using natural keys that change or contain nulls as primary keys without surrogate hashing.
- [!] Skipping relationships tests, allowing orphaned fact rows to silently drop from inner joins in BI.

### Verification Checklist
- [ ] Layered dbt model architecture diagram/list (stg_, int_, dim_, fct_).
- [ ] SQL model definitions with explicit grain comments and incremental config where needed.
- [ ] Complete schema.yml with unique, not_null, relationships, and accepted_values tests.
- [ ] Verification checklist confirming all primary/foreign keys and business invariants are tested.
