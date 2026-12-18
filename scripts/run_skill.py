#!/usr/bin/env python3
"""Python runner and input validator for dat-dbt-dimensional-star-schema."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "209",
  "slug": "dat-dbt-dimensional-star-schema",
  "title": "Dimensional Fact and Dimension Modeling with dbt Tests",
  "description": "Designs clean Kimball-style fact and dimension tables in dbt with layered staging/mart architecture, surrogate keys, incremental strategies, and automated schema/data tests.",
  "category": "Data Analytics & Spreadsheets",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Raw Source Tables",
      "detail": "Source schemas, primary keys, update frequency, and soft-delete/CDC behavior."
    },
    {
      "field": "Target Warehouse",
      "detail": "Snowflake, BigQuery, Postgres, DuckDB, or Databricks."
    },
    {
      "field": "Core Business Entities",
      "detail": "Facts (orders, events, payments) and dimensions (customers, products, dates)."
    },
    {
      "field": "SLA & Volume",
      "detail": "Data volume and freshness requirements to decide view vs table vs incremental."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Build Staging Layer (stg_)",
      "actions": [
        "Create one staging model per raw source table: cast types, standardize timestamps to UTC, rename columns to snake_case.",
        "Keep staging models lightweight (views) with zero cross-table joins."
      ]
    },
    {
      "stepTitle": "Design Dimension Tables (dim_)",
      "actions": [
        "Define conformable dimensions (dim_customers, dim_products, dim_date) with one row per entity.",
        "Generate deterministic surrogate keys (e.g., dbt_utils.generate_surrogate_key) and handle SCD Type 1 or Type 2 history."
      ]
    },
    {
      "stepTitle": "Design Fact Tables (fct_)",
      "actions": [
        "Declare the exact grain of each fact table (e.g., one row per order_item_id) and include foreign keys to dimensions.",
        "For large append/update tables, configure incremental materialization with unique_key and lookback window for late-arriving data."
      ]
    },
    {
      "stepTitle": "Add Comprehensive dbt Tests",
      "actions": [
        "Configure schema.yml with not_null and unique on all primary keys, accepted_values on status/type columns, and relationships on foreign keys.",
        "Add singular or dbt-expectations tests for business invariants (e.g., net_amount >= 0, created_at <= updated_at)."
      ]
    },
    {
      "stepTitle": "Document and Verify Lineage",
      "actions": [
        "Write clear model and column descriptions in schema.yml for dbt docs.",
        "Run dbt build (or compile + test plan) to verify DAG execution order and zero test failures."
      ]
    }
  ],
  "rules": [
    "Naming Convention: stg_<source>__<entity>, int_<entity>_<verb>, dim_<entity>, fct_<process>.",
    "Incremental Safety: always include a 2-3 day lookback filter on updated_at when source events can arrive late.",
    "Zero-Join BI Rule: BI tools should query mart fct_/dim_ tables directly without joining raw staging tables."
  ],
  "pitfalls": [
    "Putting complex multi-table joins inside staging models, breaking DAG modularity.",
    "Using natural keys that change or contain nulls as primary keys without surrogate hashing.",
    "Skipping relationships tests, allowing orphaned fact rows to silently drop from inner joins in BI."
  ],
  "checklist": [
    "Layered dbt model architecture diagram/list (stg_, int_, dim_, fct_).",
    "SQL model definitions with explicit grain comments and incremental config where needed.",
    "Complete schema.yml with unique, not_null, relationships, and accepted_values tests.",
    "Verification checklist confirming all primary/foreign keys and business invariants are tested."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
