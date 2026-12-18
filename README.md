# Dimensional Fact and Dimension Modeling with dbt Tests (Mô hình hóa bảng Fact và Dimension theo Star Schema với dbt Tests)

> **Category / Danh mục:** Data Analytics & Spreadsheets | **Repository:** `vbc-official/dat-dbt-dimensional-star-schema` | **License:** MIT

- **EN:** Designs clean Kimball-style fact and dimension tables in dbt with layered staging/mart architecture, surrogate keys, incremental strategies, and automated schema/data tests.
- **VI:** **Mô hình hóa bảng Fact và Dimension theo Star Schema với dbt Tests** - Thiết kế bảng Fact và Dimension chuẩn Kimball trong dbt theo kiến trúc phân lớp staging/mart, dùng surrogate key, chiến lược incremental và kiểm thử schema/dữ liệu tự động.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Dimensional Fact and Dimension Modeling with dbt Tests** (**Mô hình hóa bảng Fact và Dimension theo Star Schema với dbt Tests**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Structuring raw warehouse tables (Fivetran/Airbyte/raw events) into clean BI-ready fact and dimension models.
- Fixing slow, duplicated SQL queries by centralizing business logic in tested dbt marts.
- Adding automated dbt tests (unique, not_null, relationships, accepted_values) to prevent silent pipeline corruption.

**Sample Prompts (EN / VI):**
- *"Use `dat-dbt-dimensional-star-schema` to execute Dimensional Fact and Dimension Modeling with dbt Tests for my current project."*
- *"Áp dụng skill `dat-dbt-dimensional-star-schema` (Mô hình hóa bảng Fact và Dimension theo Star Schema với dbt Tests) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Dimensional Fact and Dimension Modeling with dbt Tests."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Enforce strict 3-layer separation: Staging (1:1 cleaning/renaming), Intermediate (joins/business logic), Marts (fct_ and dim_ tables).
- Every fact table must declare an explicit, immutable grain and a unique primary key (using surrogate keys when composite).
- Test every primary key for unique + not_null and every foreign key for referential integrity.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Raw Source Tables** | Source schemas, primary keys, update frequency, and soft-delete/CDC behavior. |
| **Target Warehouse** | Snowflake, BigQuery, Postgres, DuckDB, or Databricks. |
| **Core Business Entities** | Facts (orders, events, payments) and dimensions (customers, products, dates). |
| **SLA & Volume** | Data volume and freshness requirements to decide view vs table vs incremental. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Raw Source Tables": "<Source schemas, primary keys, update frequency, >",
  "Target Warehouse": "<Snowflake, BigQuery, Postgres, DuckDB, or Databr>",
  "Core Business Entities": "<Facts (orders, events, payments) and dimensions >",
  "SLA & Volume": "<Data volume and freshness requirements to decide>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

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

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Naming Convention: stg_<source>__<entity>, int_<entity>_<verb>, dim_<entity>, fct_<process>.
- Incremental Safety: always include a 2-3 day lookback filter on updated_at when source events can arrive late.
- Zero-Join BI Rule: BI tools should query mart fct_/dim_ tables directly without joining raw staging tables.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Putting complex multi-table joins inside staging models, breaking DAG modularity.
- [!] Using natural keys that change or contain nulls as primary keys without surrogate hashing.
- [!] Skipping relationships tests, allowing orphaned fact rows to silently drop from inner joins in BI.

### Verification Checklist
- [ ] Layered dbt model architecture diagram/list (stg_, int_, dim_, fct_).
- [ ] SQL model definitions with explicit grain comments and incremental config where needed.
- [ ] Complete schema.yml with unique, not_null, relationships, and accepted_values tests.
- [ ] Verification checklist confirming all primary/foreign keys and business invariants are tested.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dat-dbt-dimensional-star-schema.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dat-dbt-dimensional-star-schema` (Windows) or `~/.gemini/config/plugins/dat-dbt-dimensional-star-schema` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dat-dbt-dimensional-star-schema/` into `.agents/skills/dat-dbt-dimensional-star-schema` or `.claude/skills/dat-dbt-dimensional-star-schema`.

### Repository Layout / Cấu trúc tệp
```text
dat-dbt-dimensional-star-schema/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dat-dbt-dimensional-star-schema/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
