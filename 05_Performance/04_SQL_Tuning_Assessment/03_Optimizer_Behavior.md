
# Oracle Optimizer Behavior

## Overview

This document summarizes the Oracle Cost-Based Optimizer (CBO) behavior observed during the execution of the SQL reporting workload included in the Oracle Banking Database project.

The analysis is based on runtime execution statistics and execution plans collected using `GATHER_PLAN_STATISTICS` and `DBMS_XPLAN.DISPLAY_CURSOR`.

The objective is to understand how Oracle selected execution plans and evaluate those decisions within the context of the observed reporting workload.

The original analysis covers all fifteen SQL reports. Reports 01–03 were subsequently revalidated, while Reports 04–15 retain their historical analysis snapshots.

---
## Optimizer Characteristics

The Oracle Cost-Based Optimizer selects execution plans based on estimated resource requirements, available access paths, optimizer statistics, and estimated cardinalities.

The selected execution plans reflect the optimizer's cost estimates under the conditions present during optimization.

Estimated optimizer cost does not represent actual execution time or guarantee optimal runtime performance.

The collected execution plans did not establish a measurable requirement for immediate optimizer intervention within the reviewed workload.

---
## Access Path Selection

The optimizer selected different access paths depending on estimated data access requirements.

Observed access methods included:

- TABLE ACCESS FULL
- INDEX RANGE SCAN
- INDEX UNIQUE SCAN
- INDEX FAST FULL SCAN
- TABLE ACCESS BY INDEX ROWID

Full table scans were commonly selected for analytical reports processing a substantial portion of transactional data.

Index access paths were observed for selective lookups and operations that could benefit from existing index structures.

INDEX FAST FULL SCAN also appeared where index-based processing did not require ordered access.

Access path decisions should be evaluated using predicate selectivity, cardinality estimates, index statistics, clustering factor, and actual resource consumption.

The presence of a particular access path does not independently establish its efficiency or inefficiency.

---
## Join Strategy

Hash Join was commonly observed throughout the reporting workload.

Hash joins are frequently suitable when:

- relatively large data sets are joined,
- equality join conditions are available,
- analytical reporting processes many rows.

Nested Loops appeared primarily in operations involving smaller row sources and indexed lookups.

Merge Join represents another available join strategy, particularly when sorted row sources are suitable for the join operation.

Join method selection depends on estimated cardinalities, access paths, join conditions, available memory, and optimizer cost estimates.

Hash joins may require temporary storage when available workarea memory is insufficient.

The collected evidence did not establish a requirement to replace the observed join strategies.

---
## Aggregation Strategy

The execution plans included aggregation operators supporting different reporting requirements.

Observed operations included:

- HASH GROUP BY
- HASH GROUP BY ROLLUP
- HASH GROUP BY PIVOT
- SORT GROUP BY

Hash aggregation can perform grouping without requiring a conventional sort of the complete input row set.

Sort-based aggregation may also be appropriate depending on the SQL requirements, available ordering, and optimizer cost estimates.

Aggregation performance depends on input cardinality, grouping cardinality, available memory, and temporary storage requirements.

The presence of a hash-based aggregation operator does not independently establish superior performance compared with alternative aggregation strategies.

---
## Window Function Processing

Several reports relied on analytical SQL functions.

Observed optimizer operations included:

- WINDOW SORT
- WINDOW SORT PUSHED RANK

Analytical functions used throughout the reporting workload included:

- ROW_NUMBER()
- DENSE_RANK()
- CUME_DIST()
- LAG()

These functions support ranking, distribution analysis, and period-based comparisons.

Window operations may require sorting and additional workarea memory depending on partitioning, ordering requirements, and input cardinality.

The presence of a window sort operation does not automatically indicate unnecessary sorting or a performance problem.

No measurable tuning requirement associated with the observed window operations was established within the available execution evidence.

---
## Temporary Table Transformation

Several complex dashboard reports used temporary table transformation.

Oracle materialized intermediate result sets that could be reused during subsequent execution plan operations.

Materialization may reduce repeated computation or repeated processing of common table expressions.

However, materialization may also introduce additional memory, temporary storage, and processing requirements.

The presence of temporary table transformation does not independently demonstrate a performance improvement over alternative execution strategies.

No requirement to manually influence the observed transformations was identified within the reviewed workload.

---
## Full Table Scan Decisions

Full Table Scan was frequently selected for large reporting queries.

This behavior is consistent with reports processing:

- complete customer populations,
- complete account portfolios,
- large portions of transaction history,
- analytical summaries.

When a substantial portion of a table is required, index-based table access may involve more block visits than a Full Table Scan.

However, the relative performance of these access paths depends on predicate selectivity, index coverage, clustering factor, caching, and execution conditions.

Replacing a Full Table Scan with index access is not automatically considered an optimization.

Any proposed access path change should be supported by measurable evidence and controlled performance comparisons.

---
## Cardinality Estimation

Estimated row counts were compared with actual runtime row counts throughout the reporting workload.

Cardinality differences were observed in several execution plans.

When a plan operation starts multiple times, the `Starts` value should be considered when comparing estimated and actual row counts.

Cardinality estimation errors may influence:

- access path selection,
- join order,
- join method selection,
- aggregation strategy,
- workarea memory requirements.

Significant estimation errors should be investigated in relation to their potential impact on execution performance.

The available evidence did not establish a cardinality-related problem requiring immediate corrective action.

This does not imply that all cardinality estimates were accurate or that estimation differences could not affect optimizer decisions under different conditions.

---
## Optimizer Stability

The collected execution plans represent the optimizer behavior observed during specific laboratory executions.

The assessment does not establish long-term execution plan stability or the absence of future performance regressions.

Execution plans may change as:

- data volume changes,
- optimizer statistics change,
- bind values and data distributions vary,
- index structures change,
- optimizer settings or Oracle versions change.

Execution plan stability should be evaluated through repeated observations and runtime comparisons under representative workload conditions.

No requirement for plan-influencing optimizer hints was established within the reviewed execution evidence.

The `GATHER_PLAN_STATISTICS` hint was used for diagnostic purposes rather than to force access paths or join methods.

---
## Overall Assessment

The collected execution plans demonstrate optimizer decisions consistent with the analytical characteristics of the SQL reporting workload.

The observed behavior includes:

- access path selection,
- join method selection,
- aggregation strategies,
- window operations,
- temporary table transformations.

These operations were evaluated together with runtime statistics, cardinality observations, and reporting requirements.

No measurable requirement for immediate optimizer intervention was identified within the scope of the assessment.

Alternative execution strategies were not established to be inferior or superior through controlled performance comparisons.

---
## Conclusion

The Oracle Cost-Based Optimizer selected execution plans that reflect the available statistics, index structures, and estimated workload characteristics.

Based on the collected execution plans and runtime statistics, no immediate requirement to override the observed optimizer decisions through SQL rewrites or plan-influencing hints was established.

The assessment is limited to the observed laboratory workload and available execution evidence.

It does not establish optimal performance, long-term execution plan stability, or equivalent behavior under production workload conditions.

Future optimizer-related tuning decisions should follow the evidence-based methodology defined in `01_SQL_Tuning_Methodology.md`.
