#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="209"
SKILL_SLUG="dat-dbt-dimensional-star-schema"
REPO_URL="https://github.com/vbc-official/dat-dbt-dimensional-star-schema.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Raw Source Tables" "Source schemas, primary keys, update frequency, and soft-delete/CDC behavior."
  printf '  - %s: %s\n' "Target Warehouse" "Snowflake, BigQuery, Postgres, DuckDB, or Databricks."
  printf '  - %s: %s\n' "Core Business Entities" "Facts (orders, events, payments) and dimensions (customers, products, dates)."
  printf '  - %s: %s\n' "SLA & Volume" "Data volume and freshness requirements to decide view vs table vs incremental."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Layered dbt model architecture diagram/list (stg_, int_, dim_, fct_)."
  printf '%s\n' "2. [ ] SQL model definitions with explicit grain comments and incremental config where needed."
  printf '%s\n' "3. [ ] Complete schema.yml with unique, not_null, relationships, and accepted_values tests."
  printf '%s\n' "4. [ ] Verification checklist confirming all primary/foreign keys and business invariants are tested."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Build Staging Layer (stg_)"
  printf '   - %s\n' "Create one staging model per raw source table: cast types, standardize timestamps to UTC, rename columns to snake_case."
  printf '   - %s\n' "Keep staging models lightweight (views) with zero cross-table joins."
  printf '%s\n' "2. Design Dimension Tables (dim_)"
  printf '   - %s\n' "Define conformable dimensions (dim_customers, dim_products, dim_date) with one row per entity."
  printf '   - %s\n' "Generate deterministic surrogate keys (e.g., dbt_utils.generate_surrogate_key) and handle SCD Type 1 or Type 2 history."
  printf '%s\n' "3. Design Fact Tables (fct_)"
  printf '   - %s\n' "Declare the exact grain of each fact table (e.g., one row per order_item_id) and include foreign keys to dimensions."
  printf '   - %s\n' "For large append/update tables, configure incremental materialization with unique_key and lookback window for late-arriving data."
  printf '%s\n' "4. Add Comprehensive dbt Tests"
  printf '   - %s\n' "Configure schema.yml with not_null and unique on all primary keys, accepted_values on status/type columns, and relationships on foreign keys."
  printf '   - %s\n' "Add singular or dbt-expectations tests for business invariants (e.g., net_amount >= 0, created_at <= updated_at)."
  printf '%s\n' "5. Document and Verify Lineage"
  printf '   - %s\n' "Write clear model and column descriptions in schema.yml for dbt docs."
  printf '   - %s\n' "Run dbt build (or compile + test plan) to verify DAG execution order and zero test failures."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Naming Convention: stg_<source>__<entity>, int_<entity>_<verb>, dim_<entity>, fct_<process>."
  printf '  * %s\n' "Incremental Safety: always include a 2-3 day lookback filter on updated_at when source events can arrive late."
  printf '  * %s\n' "Zero-Join BI Rule: BI tools should query mart fct_/dim_ tables directly without joining raw staging tables."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
