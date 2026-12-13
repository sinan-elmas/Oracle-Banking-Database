
# Performance

This module contains developer-focused performance analysis for the **Oracle Banking Database** project.

It evaluates SQL statements, execution plans, indexes, optimizer behavior, and PL/SQL runtime evidence using an evidence-driven approach.

The objective is to identify justified performance improvement opportunities without introducing unnecessary changes to application code, database objects, or configuration.

## Target Environment

- Oracle AI Database 26ai Enterprise Edition
- Version `23.26.1.0.0`
- Schema `BANKING_DB`
- Oracle SQL Developer 24.3.1.347
- Windows 11 / Docker

## Directory Structure

```text
05_Performance/
├── 01_Baseline/
├── 02_Execution_Plans/
├── 03_Index_Analysis/
├── 04_SQL_Tuning_Assessment/
├── 05_PLSQL_Performance_Review/
└── README.md
```

## Modules

| Directory | Purpose |
|---|---|
| [01_Baseline](01_Baseline/) | Table, index, statistics, constraint, and foreign-key baseline |
| [02_Execution_Plans](02_Execution_Plans/) | Actual execution-plan analysis, SQL execution metrics, optimizer estimates, and access-path evaluation for the 15 SQL reports |
| [03_Index_Analysis](03_Index_Analysis/) | Index usage evidence, selectivity, clustering factor, foreign-key coverage, and optimization assessment |
| [04_SQL_Tuning_Assessment](04_SQL_Tuning_Assessment/) | Evidence-based tuning methodology, SQL rewrite assessment, optimizer behavior, and final tuning decisions |
| [05_PLSQL_Performance_Review](05_PLSQL_Performance_Review/) | PL/SQL object inventory, compiler settings, shared SQL area coverage, SQL resource consumption, and cursor load and invalidation analysis |

## Review Workflow

The performance review follows five stages:

1. Establish the schema and statistics baseline.
2. Examine actual execution plans and SQL execution metrics.
3. Evaluate existing indexes and index coverage.
4. Assess potential SQL tuning opportunities.
5. Review PL/SQL compilation metadata and associated SQL runtime activity.

Each stage provides diagnostic evidence for subsequent analysis and tuning decisions.

## Analysis Principles

- Runtime evidence is preferred over assumptions.
- Optimizer cost is not interpreted as execution time.
- Estimated cardinality and actual row counts are evaluated together where actual execution statistics are available.
- Full table scans are not automatically treated as performance problems.
- Index access is not automatically considered more efficient than a full table scan.
- An index is not considered unused solely because it is absent from the current shared SQL area.
- Index statistics and selectivity indicators are interpreted within the relevant query and workload context.
- Total resource consumption and resource consumption per execution are evaluated separately.
- Additional indexes, hints, SQL rewrites, or statistics changes are recommended only when supported by sufficient evidence.
- Cumulative SQL cursor statistics are not treated as isolated execution measurements.
- SQL activity associated with PL/SQL objects is not treated as complete PL/SQL profiling.
- Point-in-time measurements and optimizer statistics are documented with their limitations.

Performance analysis remains separate from the instance-level DBA monitoring module under `07_DBA/09_Performance`.

## Review Summary

### Baseline

The baseline review documents the schema structure, table and index statistics, constraints, and foreign-key relationships.

These observations establish the technical context required for execution-plan and index analysis.

### Execution Plans

The module contains documented execution-plan assessments for 15 SQL reports.

Reports 01 through 03 were revalidated in the latest reviewed environment.

The remaining reports retain their historical execution-plan observations and are not presented as newly validated runtime measurements.

### Index Analysis

The index review evaluates observed index references, selectivity indicators, clustering factors, and foreign-key index coverage.

Missing shared-pool references are not treated as proof that an index is unused.

Potential coverage gaps and other observations are documented without automatically recommending index creation, removal, or rebuilding.

### SQL Tuning Assessment

The tuning assessment evaluates SQL structure, optimizer behavior, access paths, and potential rewrite opportunities.

The reviewed evidence does not establish a requirement for immediate SQL rewrites, optimizer hints, or additional indexes.

Potential investigation candidates and review conditions are documented separately from confirmed tuning requirements.

### PL/SQL Performance Review

The PL/SQL review established a compilation and configuration baseline for 25 PL/SQL objects, including nine package specifications, nine package bodies, and seven triggers.

All reviewed objects were valid, and all ten inventory checks passed.

The final SQL activity snapshot represented three of the sixteen reviewed runtime objects.

The captured SQL metrics identify relative investigation priorities but do not establish a PL/SQL performance bottleneck requiring immediate intervention.

Both PL/SQL review scripts were successfully executed, covering eleven diagnostic queries.

Detailed findings and measurements are documented in the corresponding module directories.

## Limitations

The performance review was conducted in a project/development environment.

The collected evidence includes historical observations and measurements obtained during subsequent revalidation.

These observations must not be interpreted as a single synchronized workload snapshot or a controlled before-and-after performance benchmark.

Additional limitations include:

- Shared-pool statistics are transient and do not provide complete historical workload coverage.
- Cumulative cursor statistics may include activity from multiple executions.
- Index usage observations do not establish complete index usage history.
- Execution plans may change with statistics, bind values, data distribution, and optimizer conditions.
- Not every historical execution plan was revalidated in the latest environment.
- SQL activity associated with PL/SQL objects does not represent complete application runtime behavior.
- Sustained production workload, throughput, and concurrency behavior were not established by this review.

The module does not claim that every SQL statement, index, or PL/SQL operation is optimal.

## Final Assessment

The performance review establishes a documented technical baseline and identifies potential areas for further investigation.

The collected evidence does not currently justify immediate SQL rewrites, index changes, PL/SQL modifications, optimizer hints, or database configuration changes solely for performance purposes.

The existing implementation is retained.

Future tuning decisions should be supported by current runtime evidence, workload requirements, and relevant execution-plan analysis.

## Safety

The performance scripts are diagnostic, read-only, and report-oriented.

They do not:

- create, drop, rebuild, disable, or modify application objects;
- insert, update, or delete application data;
- gather or modify optimizer statistics;
- recompile PL/SQL objects;
- flush the shared pool or cursors;
- modify compiler settings or database instance parameters.

Separate workload-generation activities used during the review are not part of the diagnostic scripts.
