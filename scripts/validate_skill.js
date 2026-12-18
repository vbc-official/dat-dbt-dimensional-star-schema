#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
