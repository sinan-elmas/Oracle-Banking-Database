
# SQL Tuning Methodology

## Purpose

The purpose of this methodology is to establish a consistent, evidence-based approach for evaluating SQL tuning opportunities within the Oracle Banking Database project.

Rather than applying optimization techniques indiscriminately, SQL statements are reviewed using actual runtime statistics, execution plans, and optimizer behavior before any tuning recommendation is made.

The objective is to improve performance only when measurable evidence supports a change.

---
## Tuning Philosophy

SQL tuning in this project follows the principle of **evidence before optimization**.

A SQL statement is not rewritten simply because an alternative implementation exists.

Optimization recommendations are considered when execution statistics, resource consumption, response-time requirements, or workload characteristics indicate a potential need for improvement.

This approach avoids unnecessary complexity and preserves SQL readability and maintainability.

---
## Analysis Workflow

SQL reports follow the same evaluation methodology.

1. Execute the SQL statement using `GATHER_PLAN_STATISTICS` and fetch the complete result set where applicable.

2. Collect runtime statistics from `V$SQL`.

3. Retrieve the actual execution plan using `DBMS_XPLAN.DISPLAY_CURSOR`.

4. Review optimizer decisions.

5. Evaluate index usage.

6. Review cardinality estimates.

7. Determine whether SQL tuning is justified.

If a tuning change is proposed, the following additional steps are required:

8. Test the proposed change under controlled and comparable execution conditions.

9. Verify that the modified SQL preserves the required functional results.

10. Compare runtime statistics and execution plans before and after the change.

A tuning change is recommended only when the collected evidence supports its expected benefit.

---
## Evaluation Criteria

Each SQL statement is reviewed using the following criteria.

### Runtime Performance

The following metrics are evaluated:

- Buffer Gets
- Physical Reads
- CPU Time
- Elapsed Time
- Rows Processed
- Executions

These measurements represent recorded runtime behavior rather than estimated optimizer cost.

Statistics obtained from `V$SQL` are generally cumulative for a child cursor.

When evaluating an individual execution, the corresponding SQL ID and child cursor should be identified, and metric differences should be calculated where applicable.

Execution counts and fetch completion should also be considered when interpreting runtime statistics.

Total resource consumption and resource consumption per execution should be evaluated separately.

Comparisons should account for execution conditions, data volume, bind values, cache state, and concurrent workload where relevant.

---
### Execution Plan

The execution plan is reviewed for:

- Access paths
- Join methods
- Aggregation methods
- Window operations
- Temporary table transformations
- Predicate evaluation

Actual execution statistics are reviewed where available.

The optimizer's decisions are evaluated in the context of the reporting workload rather than isolated plan operators.

The presence of a particular execution plan operation does not independently establish a performance problem or improvement.

Optimizer cost represents an estimated relative execution cost and should not be interpreted as actual execution time.

---
### Cardinality

Estimated row counts are compared with actual row counts.

When a plan operation starts multiple times, the `Starts` value should be considered when comparing estimated and actual row counts.

Minor estimation differences do not necessarily indicate a performance problem.

Significant estimation errors should be investigated, particularly when they may contribute to inefficient access paths, join methods, or resource consumption.

Missing or stale statistics, data skew, and column correlations may contribute to cardinality estimation errors.

---
### Index Usage

The selected access path is reviewed together with predicate selectivity, index statistics, clustering factor, and workload characteristics.

Index key diversity alone does not determine whether index access is appropriate for a particular SQL statement.

The presence of a Full Table Scan does not automatically indicate a tuning opportunity.

Large analytical reports may benefit from scanning an entire table instead of performing many index lookups.

---
## SQL Rewrite Criteria

A SQL rewrite may be considered when one or more of the following conditions are identified:

- Repeated unnecessary table access
- Redundant joins
- Avoidable sorting
- Inefficient aggregation
- Poor predicate placement

Alternative SQL syntax alone is not considered sufficient justification.

A proposed rewrite should preserve the required functional results and demonstrate a measurable benefit under comparable execution conditions before being recommended.

---
## Optimizer Hint Policy

Hints that influence optimizer access paths, join methods, or query transformations are intentionally avoided unless supported by measurable evidence.

The `GATHER_PLAN_STATISTICS` hint is used for diagnostic purposes to collect runtime execution plan statistics rather than to force a particular access path or join method.

Plan-influencing hints may become less effective or inappropriate as:

- data volume changes,
- optimizer statistics change,
- workload characteristics evolve,
- Oracle versions evolve.

The Oracle Cost-Based Optimizer is therefore preferred without unnecessary plan-influencing hints.

Any proposed hint should be validated through controlled performance comparisons.

---
## Full Table Scan Evaluation

A Full Table Scan is not automatically treated as a performance problem.

For analytical SQL reports, Oracle may choose a Full Table Scan when:

- a large percentage of rows is processed,
- aggregation dominates execution cost,
- index-based table access would require extensive block visits,
- the estimated cost of scanning the table is lower than alternative access paths.

Such decisions are evaluated using execution plans, runtime statistics, and workload characteristics.

The presence of a Full Table Scan does not independently justify index creation or SQL rewriting.

Determining whether an alternative access path provides better performance requires a controlled comparison.

---
## Documentation Standard

Each tuning assessment follows a consistent structure:

- Objective
- Runtime observations
- Execution plan findings
- Optimizer behavior
- Tuning assessment
- Final recommendation

Historical measurements are preserved as analysis snapshots.

Subsequent measurements and controlled comparisons should be documented separately where applicable.

This format ensures consistent documentation across all SQL reports.

---
## Summary

SQL tuning decisions throughout this project are based on measured execution behavior rather than assumptions.

The methodology emphasizes actual runtime statistics, execution plan analysis, optimizer behavior, and workload characteristics before recommending any SQL rewrite or structural optimization.

The absence of a demonstrated tuning requirement does not establish that a SQL statement is optimal for every workload.

This approach promotes maintainable SQL while avoiding unnecessary tuning that is not supported by measurable evidence.
