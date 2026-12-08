# Execution Plan Analysis Methodology

## Purpose

This document defines the standard methodology used to
evaluate the execution plans of all 15 SQL reports in
the Oracle Banking Database project.

The analysis focuses on:

- Actual execution plans
- Runtime performance statistics
- Access paths
- Join methods
- Cardinality estimation
- Logical and physical I/O
- Memory usage and temporary-disk spills
- Evidence-based optimization decisions

The objective is to identify measurable performance
problems without introducing unnecessary SQL rewrites,
indexes, optimizer hints, or statistics changes.

## Analysis Workflow

All 15 SQL reports follow the same analysis methodology
using the following reusable scripts:

- `02_SQL_Execution_Metrics.sql`
- `03_Actual_Execution_Plan.sql`

The original SQL report files are maintained in their
existing project directory to avoid code duplication.

### Step 1 - Prepare the Target SQL

Add the GATHER_PLAN_STATISTICS hint to the main SELECT
statement of the target SQL report.

```sql
SELECT /*+ GATHER_PLAN_STATISTICS */
    ...
FROM ...;
```

For reports containing Common Table Expressions (CTEs),
the hint is added to the main SELECT statement.

The hint is used to collect runtime execution statistics,
not to enforce a particular access path or join method.

The original business logic must remain unchanged.

### Step 2 - Check Existing Cursor Statistics

Use `02_SQL_Execution_Metrics.sql` to determine whether
the target SQL statement already exists in the shared pool.

The cursor identification query uses SQL_FULLTEXT to
search the complete SQL statement, including hints
located beyond the SQL_TEXT length limit.

If the target child cursor already exists, record its
current performance metrics before executing the report.

These values provide the baseline for delta analysis.

### Step 3 - Execute the Target SQL

Execute the target SQL report using Oracle SQL Developer.

Fetch all result rows before collecting performance
metrics and actual execution plan statistics.

In Oracle SQL Developer, navigate to the end of the
result grid using Ctrl + End.

Displaying the initial result rows does not necessarily
mean that the complete result set has been fetched.

### Step 4 - Identify the Target Cursor

Execute the cursor identification query in:

`02_SQL_Execution_Metrics.sql`

Identify the correct:

- SQL ID
- Child Number
- Plan Hash Value
- Parsing Schema
- Last Active Time

The SQL ID and child number must correspond to the
target report execution.

### Step 5 - Collect Runtime Performance Metrics

Execute the second query in:

`02_SQL_Execution_Metrics.sql`

Provide the identified SQL ID and child number.

Verify fetch completion and calculate metric deltas
when the cursor has been executed previously.

### Step 6 - Retrieve the Actual Execution Plan

Execute:

`03_Actual_Execution_Plan.sql`

Provide the same SQL ID and child number used during
runtime metric collection.

The target SQL should not be executed again between
metric collection and execution plan retrieval.

### Step 7 - Evaluate and Document the Results

Evaluate the collected performance metrics and actual
execution plan.

Document the report-specific findings, cardinality
assessment, and optimization decision in the
corresponding Markdown file.

## Runtime Statistics Collection

Runtime performance metrics are collected from V$SQL.

| Metric | Description |
|---|---|
| SQL_ID | Identifier of the SQL statement |
| CHILD_NUMBER | Child cursor number |
| PLAN_HASH_VALUE | Identifier of the execution plan |
| EXECUTIONS | Number of executions |
| END_OF_FETCH_COUNT | Number of fully fetched executions |
| FETCHES | Number of fetch calls |
| ROWS_PROCESSED | Number of rows processed |
| BUFFER_GETS | Logical buffer accesses |
| DISK_READS | Recorded physical reads |
| ELAPSED_TIME | Database-side elapsed time |
| CPU_TIME | CPU time consumed |

Elapsed time and CPU time are converted from
microseconds to seconds by the collection script.

### Fetch Completion Verification

END_OF_FETCH_COUNT is used to verify whether a SELECT
execution has been fully fetched.

For a newly executed cursor, an execution count of 1
and an end-of-fetch count of 1 indicate that the
execution completed its fetch process.

For a previously executed cursor, verify the change
in EXECUTIONS and END_OF_FETCH_COUNT.

A successful single-execution measurement should show:

| Metric | Expected Delta |
|---|---:|
| EXECUTIONS | 1 |
| END_OF_FETCH_COUNT | 1 |

Incomplete fetches must not be treated as complete
report executions.

FETCHES represents fetch calls rather than the number
of returned rows.

### Cumulative Statistics and Delta Analysis

V$SQL metrics are cumulative for each child cursor.

When a cursor has been executed multiple times, its
current metric values must not be interpreted as the
resource consumption of the latest execution.

To isolate a single execution, record the metrics
before and after the target execution.

```text
Execution Metric = After Value - Before Value
```

For example:

| Metric | Before | After | Delta |
|---|---:|---:|---:|
| Executions | 3 | 4 | 1 |
| End of Fetch Count | 0 | 1 | 1 |
| Fetches | 3 | 214 | 211 |
| Rows Processed | 300 | 21,303 | 21,003 |
| Buffer Gets | 3,066 | 4,069 | 1,003 |
| Disk Reads | 0 | 0 | 0 |
| Elapsed Seconds | 0.160650 | 0.245194 | 0.084544 |
| CPU Seconds | 0.138761 | 0.211157 | 0.072396 |

This example represents the measurements collected
during the Report 01 performance analysis.

Delta analysis requires:

- The same SQL ID and child cursor
- The same cursor instance remaining in the shared pool
- No intervening executions by other sessions
- No cursor replacement or statistics reset
- Verification of complete result fetching

If these conditions cannot be established, the
measurement must not be presented as an isolated
single-execution result.

For a newly created cursor with one completed execution,
the cumulative metrics can be used directly.

## Execution Plan Evaluation

Actual execution plans are retrieved using:

```sql
SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY_CURSOR(
        '&sql_id',
        &child_number,
        'ALLSTATS LAST +PREDICATE +ALIAS'
    )
);
```

The format options provide:

| Option | Purpose |
|---|---|
| ALLSTATS | Available I/O and memory runtime statistics |
| LAST | Statistics for the last execution |
| +PREDICATE | Access and filter predicate information |
| +ALIAS | Query block and object alias information |

Unlike EXPLAIN PLAN, actual cursor statistics allow
estimated row counts to be compared with observed
runtime row counts.

The target cursor must remain available in the shared
pool, and the required runtime statistics must have
been collected.

ALLSTATS LAST represents the last execution of the
specified child cursor, which may belong to another
session if the cursor is shared.

### Access Path Analysis

Evaluate the selected access paths, including:

- TABLE ACCESS FULL
- TABLE ACCESS BY INDEX ROWID
- INDEX UNIQUE SCAN
- INDEX RANGE SCAN
- INDEX FULL SCAN
- INDEX FAST FULL SCAN
- Index Join

Full table scans are not automatically considered
performance problems.

The suitability of an access path depends on data
volume, selectivity, required columns, and observed
resource consumption.

### Join Method Analysis

Evaluate the selected join methods, including:

- NESTED LOOPS
- HASH JOIN
- MERGE JOIN

Consider the input row counts, join predicates,
operation starts, and observed resource consumption.

A particular join method should not be considered
inefficient without supporting execution evidence.

### Aggregation and Sorting Analysis

Review aggregation, sorting, and analytical operations,
including:

- HASH GROUP BY
- SORT GROUP BY
- SORT ORDER BY
- WINDOW SORT
- Other report-specific operations

Evaluate the number of processed rows and available
workarea statistics.

### Runtime Operation Statistics

| Column | Description |
|---|---|
| Starts | Number of operation starts |
| E-Rows | Estimated rows per operation start |
| A-Rows | Actual rows produced across operation starts |
| A-Time | Observed operation elapsed time |
| Buffers | Logical buffer accesses |
| Reads | Physical reads, when displayed |
| OMem | Estimated memory required for optimal execution |
| 1Mem | Estimated memory required for one-pass execution |
| Used-Mem | Observed workarea memory usage |

Buffers and A-Time may include the consumption of
child operations.

Therefore, values from all execution plan operations
must not be added together to calculate total
statement resource consumption.

Use the statement-level metrics and root operation
statistics for overall resource evaluation.

### Predicate and Alias Analysis

Predicate information is used to identify:

- Access predicates
- Filter predicates
- Join conditions
- Predicate placement

Query block names and object aliases are used to
associate execution plan operations with the original
SQL statement, including CTEs and transformed query
blocks.

## Cardinality Analysis

Cardinality analysis compares optimizer estimates
with actual runtime row counts.

When an operation has one start:

```text
Estimated Rows = E-Rows
Actual Rows    = A-Rows
```

When an operation has multiple starts, the estimated
total row count can be approximated as:

```text
Estimated Total Rows = E-Rows x Starts
```

Compare this value with A-Rows, which represents
the observed rows across all operation starts.

The analysis considers:

- Accurate cardinality estimates
- Cardinality underestimation
- Cardinality overestimation
- Repeated operation starts
- Estimation differences affecting join decisions
- Estimation differences affecting resource usage

Missing estimated row counts must not be interpreted
as zero-row estimates.

A cardinality difference alone does not justify
statistics collection or SQL tuning.

Its effect on the execution plan and observed
performance must also be evaluated.

## Optimization Decision Criteria

Optimization decisions must be based on measurable
or technically significant performance findings.

Potential optimization indicators include:

- Excessive logical or physical I/O
- Significant cardinality estimation errors
- Inefficient repeated operation starts
- Inappropriate access paths
- Inefficient join methods
- Temporary-disk spills
- Excessive CPU consumption
- Unnecessary processing of large data sets
- Significant execution time

The following changes must not be implemented
without supporting evidence:

- Additional index creation
- SQL rewrites
- Optimizer hints that enforce plan choices
- Statistics collection
- Database configuration changes

When the existing execution plan is appropriate
for the observed workload, the original SQL and
database object design should be retained.

Any implemented optimization must be followed by
functional validation and equivalent before-and-after
performance measurements.

Measurements collected under different cache,
dataset, or execution conditions must not be
presented as controlled tuning improvements.

## Documentation Standard

Each SQL report has a corresponding Markdown file
containing the following sections:

1. Overview
2. Analysis Method
3. Environment
4. Cursor Summary
5. Execution Plan Highlights
6. Cardinality Review
7. Assessment
8. Optimization Decision
9. Final Status

Each report documents its own execution metrics,
execution plan observations, and optimization decision.

The reusable SQL scripts and common analysis
methodology are maintained centrally to avoid
duplicating SQL collection logic across all 15 reports.

Performance conclusions apply to the observed
execution, dataset, and environment.

## Summary

All 15 SQL reports are evaluated using the same
execution plan analysis and runtime statistics
collection methodology.

The process combines:

- Complete result fetching
- Explicit SQL ID and child cursor identification
- V$SQL performance metrics
- Fetch completion verification
- Delta analysis when required
- Actual execution plan statistics
- Cardinality evaluation
- Evidence-based optimization decisions

The analysis scripts are read-only.

SQL logic, indexes, statistics, and database objects
are retained unless a measurable or technically
significant performance issue justifies a change.
