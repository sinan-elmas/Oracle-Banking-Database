
# Index Analysis

This directory evaluates the indexing strategy using schema metadata, optimizer statistics, and cached execution-plan evidence.

The objective is to identify index characteristics, evaluate foreign-key leading-column coverage, and support evidence-based index optimization decisions.

## Contents

| File | Purpose |
|---|---|
| `01_Index_Usage_Evidence.sql` / `.md` | Index references observed in cached execution plans |
| `02_Index_Selectivity_Analysis.sql` / `.md` | Selectivity, clustering factor, and optimizer statistics |
| `03_Index_Coverage_Analysis.sql` / `.md` | Constraint inventory, foreign-key leading-column coverage, and index structures |
| `04_Index_Optimization_Decisions.md` | Evidence-based index optimization decisions |

## Historical Findings

The original analysis snapshot contained:

| Metric | Value |
|---|---:|
| Application / Constraint Indexes | 81 |
| Oracle-Managed LOB Indexes | 8 |
| Total `USER_INDEXES` Rows | 89 |
| Function-Based Indexes | 1 |
| Bitmap Indexes | 0 |
| Foreign Keys | 28 |

The original analysis reported leading-column index coverage for all 28 foreign keys within its defined matching criteria.

These values represent the original analysis snapshot. Current results may differ as the schema, statistics, shared pool, and workload evolve.

## Analysis Scope

- LOB and `IOT - TOP` indexes are excluded from application index analysis.
- Cached execution-plan references do not independently prove actual index operation execution or usage frequency.
- An index marked `NOT OBSERVED` is not automatically classified as unused.
- Index selectivity measures index key diversity relative to the table row count and does not represent query predicate selectivity.
- Clustering factor should be evaluated relative to table blocks and row counts.
- The revised foreign-key coverage analysis evaluates valid, visible, non-partitioned NORMAL and FUNCTION-BASED NORMAL indexes, excluding disabled function-based indexes.
- All foreign-key columns must appear within the leading N index columns, regardless of their order within those columns.

## Decision

No evidence requiring immediate index creation, removal, rebuild, disablement, or redesign was identified within the scope of the collected analysis.

The existing index structure is retained pending further evidence from representative workloads, actual execution plans, runtime metrics, and controlled performance comparisons.

## Safety

All SQL scripts are read-only and do not modify indexes, constraints, optimizer statistics, or other database objects.
