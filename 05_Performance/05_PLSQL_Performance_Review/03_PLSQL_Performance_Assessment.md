
# PL/SQL Performance Assessment

## Purpose

This document records the PL/SQL performance assessment for the Oracle Banking Database project.

The assessment is based on evidence collected by the PL/SQL performance review scripts. Its purpose is to document runtime observations, identify potential review candidates, and determine whether the collected evidence justifies any performance-related changes.

The assessment follows an evidence-driven approach without introducing unnecessary code, index, compiler, or database configuration changes.

## Environment

| Property | Value |
|---|---|
| Database | Oracle AI Database 26ai Enterprise Edition |
| Version | 23.26.1.0.0 |
| Schema | BANKING_DB |
| Tool | Oracle SQL Developer |
| Environment | Project / Development |
| Runtime inventory review | 12-DEC-2026 12:37:39 |
| Final SQL activity review | 13-DEC-2026 16:05:59 |

Report timestamps represent database server time.

## Review Scope

The PL/SQL performance review covers:

- package specifications and package bodies;
- triggers and trigger status;
- PL/SQL compilation and compiler settings;
- public subprogram inventory;
- package dependencies;
- SQL activity currently available in `V$SQL`;
- SQL execution counts;
- elapsed time and CPU time;
- logical and physical reads;
- rows processed;
- selected SQL wait-time metrics;
- resource consumption per execution;
- SQL loads and invalidations.

The following scripts provide the technical evidence for this assessment:

1. `01_PLSQL_Runtime_Inventory.sql`
2. `02_PLSQL_SQL_Activity_Review.sql`

The SQL activity review dynamically discovers package bodies and triggers in the connected schema.

## Runtime Inventory Assessment

The runtime inventory review completed successfully on 12 December 2026.

### Inventory Summary

| Metric | Result |
|---|---:|
| Package specifications | 9 |
| Package bodies | 9 |
| Triggers | 7 |
| Total PL/SQL objects | 25 |
| Valid package specifications | 9 |
| Valid package bodies | 9 |
| Valid triggers | 7 |
| Enabled triggers | 7 |
| Compilation errors | 0 |
| Low optimization level objects | 0 |
| Debug-enabled objects | 0 |
| Passed inventory checks | 10/10 |

### Compiler Configuration

The reviewed package specifications and package bodies showed consistent compiler settings.

| Setting | Observed Value |
|---|---|
| PLSQL_CODE_TYPE | INTERPRETED |
| PLSQL_OPTIMIZE_LEVEL | 2 |
| PLSQL_DEBUG | FALSE |
| PLSQL_WARNINGS | DISABLE:ALL |

No reviewed package object was flagged for a low optimization level or enabled debug compilation.

The warning configuration is recorded as an observation. Disabled compiler warnings do not establish that the source code is free from potential warnings or performance-related issues.

### Inventory Conclusion

All 25 reviewed PL/SQL objects were valid, and all seven triggers were enabled.

No compilation error or obvious compiler-configuration issue was identified by the inventory checks.

These findings establish the compilation and configuration baseline of the reviewed environment. They do not independently prove runtime performance or application correctness.

## Workload and Capture Methodology

SQL activity was reviewed using a limited workload generated in the project environment.

The workload exercised account information, available balance, customer information, and account transaction-history operations.

The review associated SQL cursor records with PL/SQL runtime objects through:

- `USER_OBJECTS.OBJECT_ID`;
- `V$SQL.PROGRAM_ID`;
- `V$SQL.PARSING_SCHEMA_NAME`.

SQL activity was examined at both object and child cursor levels.

The workload was not designed as a production load test, concurrency test, or controlled before-and-after tuning benchmark.

The reported SQL metrics are cumulative statistics for captured child cursors rather than isolated measurements of individual PL/SQL calls.

No application code, indexes, compiler settings, or instance parameters were modified as part of the SQL activity review.

## Shared SQL Area Coverage

The final SQL activity review completed successfully on 13 December 2026.

### Final Capture Summary

| Metric | Result |
|---|---:|
| Project runtime objects | 16 |
| Captured runtime objects | 3 |
| Runtime objects without capture | 13 |
| Distinct SQL IDs | 3 |
| Child cursors | 3 |
| Object capture coverage | 18.75% |

The runtime object count includes nine package bodies and seven triggers.

Package specifications are not included in the SQL activity capture scope.

### Captured Package Bodies

The following package bodies were represented in the final `V$SQL` snapshot:

- `PKG_CUSTOMER_MANAGEMENT`
- `PKG_ACCOUNT_MANAGEMENT`
- `PKG_TRANSACTION_MANAGEMENT`

### Package Bodies Without Current Capture

The following package bodies had no matching child cursor in the final snapshot:

- `PKG_AUDIT`
- `PKG_BENEFICIARY_MANAGEMENT`
- `PKG_CARD_MANAGEMENT`
- `PKG_ERROR_LOG`
- `PKG_EXCHANGE_RATE_MANAGEMENT`
- `PKG_LOG_MAINTENANCE`

### Trigger Capture

None of the seven reviewed triggers had a matching child cursor in the final snapshot.

### Capture Status Distribution

| Capture Status | Object Count |
|---|---:|
| CAPTURED | 3 |
| NO EXECUTIONS | 0 |
| NOT CAPTURED | 13 |

These capture statuses are report-defined classifications rather than Oracle object status values.

`NOT CAPTURED` means that no matching child cursor was available under the report's capture criteria. It does not demonstrate that the object has never executed.

### Capture Changes During the Review

An earlier observation during the current review contained six distinct SQL IDs and six child cursors associated with three package bodies.

The final review contained three distinct SQL IDs and three child cursors associated with the same three package bodies.

| Metric | Earlier Observation | Final Observation |
|---|---:|---:|
| Captured runtime objects | 3 | 3 |
| Distinct SQL IDs | 6 | 3 |
| Child cursors | 6 | 3 |

This change demonstrates the transient nature of shared SQL area observations.

The exact reason why the additional cursor records were no longer represented in the final report was not established.

The difference must not be interpreted as a performance improvement, a reduction in historical executions, or evidence of a database problem.

## Observed SQL Activity

### Aggregate Resource Consumption

The following totals were calculated from the final captured SQL activity.

| Metric | Result |
|---|---:|
| Child cursors | 3 |
| SQL executions | 30 |
| Rows processed | 157 |
| Buffer gets | 3,719 |
| Disk reads | 244 |
| Total elapsed time | 0.125640 s |
| Total CPU time | 0.086209 s |
| User I/O wait time | 0.046765 s |
| Application wait time | 0 s |
| Concurrency wait time | 0 s |

These totals represent the captured SQL cursor statistics.

They do not represent the total execution time, call count, or complete resource consumption of the PL/SQL application.

### Captured SQL Identification

| Package | SQL ID | Child Number | Plan Hash Value | Program Line |
|---|---|---:|---:|---:|
| PKG_CUSTOMER_MANAGEMENT | 8tpy72tv5th9d | 0 | 154681742 | 675 |
| PKG_ACCOUNT_MANAGEMENT | 9gy5gyr5nykxc | 0 | 1786539533 | 839 |
| PKG_TRANSACTION_MANAGEMENT | 95dc0q1k2sh59 | 0 | 831136735 | 476 |

All three captured cursors reported a last active time of:

`12-DEC-2026 13:50:33`

The program line values are retained as source-code investigation references. Exact source-line associations were not independently validated during the final review.

## Statement-Level Assessment

### PKG_CUSTOMER_MANAGEMENT

The captured SQL statement retrieves customer-related account, card, transaction, and beneficiary summary information.

SQL ID: `8tpy72tv5th9d`

| Metric | Result |
|---|---:|
| Executions | 10 |
| Rows processed | 10 |
| Buffer gets | 1,519 |
| Disk reads | 180 |
| Total elapsed time | 68.063 ms |
| Total CPU time | 42.370 ms |
| User I/O wait time | 34.495 ms |
| Elapsed time per execution | 6.8063 ms |
| Buffer gets per execution | 151.9 |
| Disk reads per execution | 18 |
| Rows processed per execution | 1 |

The SQL text preview contains multiple common table expressions, joins, aggregation operations, and a `UNION` operation.

This cursor recorded the highest total elapsed time, buffer gets, disk reads, and User I/O wait time within the final captured workload.

It also recorded the highest average elapsed time and physical reads per execution among the three captured cursors.

The statement is therefore the primary candidate for further investigation if future workload evidence establishes a performance concern.

However, the available measurements represent only ten recorded executions. No controlled execution-plan comparison or production performance requirement was established.

The current evidence does not justify a SQL rewrite, index change, or optimizer intervention.

### PKG_ACCOUNT_MANAGEMENT

The captured SQL statement retrieves detailed account information together with related customer and reference information.

SQL ID: `9gy5gyr5nykxc`

| Metric | Result |
|---|---:|
| Executions | 10 |
| Rows processed | 10 |
| Buffer gets | 1,510 |
| Disk reads | 38 |
| Total elapsed time | 33.902 ms |
| Total CPU time | 26.326 ms |
| User I/O wait time | 8.084 ms |
| Elapsed time per execution | 3.3902 ms |
| Buffer gets per execution | 151 |
| Disk reads per execution | 3.8 |
| Rows processed per execution | 1 |

The SQL text preview shows joins involving account, customer, individual customer, corporate customer, company, and branch information.

The statement recorded logical I/O consumption similar to the customer summary statement, while its physical reads and elapsed time were lower.

These differences provide useful investigation context but do not independently establish the causes of the observed resource consumption.

No performance-related modification is justified by the current measurements.

### PKG_TRANSACTION_MANAGEMENT

The captured SQL statement retrieves transaction history for an account.

SQL ID: `95dc0q1k2sh59`

| Metric | Result |
|---|---:|
| Executions | 10 |
| Rows processed | 137 |
| Buffer gets | 690 |
| Disk reads | 26 |
| Total elapsed time | 23.675 ms |
| Total CPU time | 17.513 ms |
| User I/O wait time | 4.186 ms |
| Elapsed time per execution | 2.3675 ms |
| Buffer gets per execution | 69 |
| Disk reads per execution | 2.6 |
| Rows processed per execution | 13.7 |

The statement retrieves transactions in which the requested account is either the source or target account.

The results are ordered by transaction date and transaction ID.

The captured statement recorded the lowest total elapsed time and logical I/O consumption among the three captured cursors.

The presence of an `OR` predicate and an ordering operation does not independently establish a tuning requirement.

No SQL rewrite or index change is justified by the current evidence.

## Resource Consumption Comparison

| Metric | CUSTOMER | ACCOUNT | TRANSACTION |
|---|---:|---:|---:|
| Executions | 10 | 10 | 10 |
| Elapsed time (ms) | 68.063 | 33.902 | 23.675 |
| CPU time (ms) | 42.370 | 26.326 | 17.513 |
| Buffer gets | 1,519 | 1,510 | 690 |
| Disk reads | 180 | 38 | 26 |
| User I/O wait (ms) | 34.495 | 8.084 | 4.186 |
| Elapsed ms/exec | 6.8063 | 3.3902 | 2.3675 |
| Buffer gets/exec | 151.9 | 151 | 69 |
| Disk reads/exec | 18 | 3.8 | 2.6 |
| Rows/exec | 1 | 1 | 13.7 |

The customer summary statement represents approximately 54.17% of the total elapsed time observed across the three captured cursors.

It also shows higher physical reads and User I/O wait time than the account detail statement, despite similar buffer gets.

These observations identify a relative investigation priority within the captured workload.

They do not establish a performance defect or demonstrate that one statement is inherently less efficient than another. The statements perform different business operations and process different amounts of data.

## Wait-Time Assessment

The object-level activity review includes three selected SQL wait-time categories.

| Wait Category | Captured Total |
|---|---:|
| User I/O | 46.765 ms |
| Application | 0 ms |
| Concurrency | 0 ms |

### User I/O Wait

The highest User I/O wait time was associated with `PKG_CUSTOMER_MANAGEMENT`.

If future measurements establish a sustained performance concern, the relevant execution plan, physical reads, access paths, and storage behavior may require investigation.

The current measurements do not establish a storage bottleneck.

### Application and Concurrency Waits

No Application or Concurrency wait time was recorded for the three captured SQL cursors.

This observation is limited to the captured workload and does not establish the absence of blocking, locking, or concurrency problems across the database.

### Wait-Time Interpretation

The reported wait categories do not constitute a complete elapsed-time breakdown.

CPU time and selected wait-time statistics must not be assumed to form mutually exclusive components that always sum exactly to the reported elapsed time.

These metrics are retained as diagnostic observations rather than an exact decomposition of application response time.

## PL/SQL Execution Time

All three captured SQL cursors reported zero `PLSQL_EXEC_TIME`.

This metric represents PL/SQL execution time associated with a SQL cursor. It does not represent the complete runtime of the package or subprogram that issued the SQL statement.

Consequently, the observed zero values do not indicate that the associated packages were never executed.

The SQL activity review is not a substitute for dedicated PL/SQL profiling.

## Loads and Invalidations

The final SQL activity review applied the following review criteria:

- `LOADS > 1`
- `INVALIDATIONS > 0`

The report returned zero matching rows.

| Metric | Result |
|---|---:|
| Reload or invalidation review candidates | 0 |

No currently captured cursor met either review condition at the time of collection.

These conditions are report-defined investigation criteria rather than universal Oracle performance thresholds.

The empty result does not establish that reloads or invalidations have never occurred.

It also does not establish that the entire database is free from shared-pool or library-cache issues.

## Assessment Result

### Confirmed Findings

The collected evidence supports the following conclusions:

- All 25 reviewed PL/SQL objects were valid.
- All seven reviewed triggers were enabled.
- No compilation errors were identified.
- All ten runtime inventory checks passed.
- Reviewed package objects used PL/SQL optimization level 2.
- Debug compilation was not enabled for the reviewed package objects.
- Three of sixteen runtime objects were represented in the final SQL capture.
- Three distinct SQL IDs and three child cursors were available.
- The customer summary statement recorded the highest total elapsed time and I/O consumption within the final captured workload.
- No captured cursor met the reload or invalidation review criteria.
- The available measurements do not provide sufficient evidence to justify an immediate performance-related modification.

### Changes Not Justified by Current Evidence

Based on the collected evidence, the following changes are not justified at this stage:

- rewriting package implementations solely for performance;
- changing trigger implementations solely for performance;
- adding or removing indexes solely because of this PL/SQL review;
- changing PL/SQL compiler settings;
- changing database memory or instance parameters;
- introducing optimizer hints into package SQL;
- modifying tested package APIs.

The absence of a justified change is a valid performance-review result.

Tuning decisions should be supported by measurable evidence, workload requirements, and relevant execution-plan analysis rather than by the desire to demonstrate that a modification was made.

## Limitations

This assessment has deliberate limitations.

`V$SQL` represents SQL activity currently retained in the shared SQL area. It is not a permanent or complete workload history.

Only three of the sixteen reviewed runtime objects were represented in the final snapshot.

The workload was generated in a project/development environment rather than under sustained production conditions.

Additional limitations include:

- SQL cursor statistics are cumulative and do not isolate individual PL/SQL calls.
- SQL execution counts do not represent package or subprogram invocation counts.
- Object-level SQL totals do not represent end-to-end PL/SQL execution times.
- Program ID association does not guarantee complete or exclusive attribution of all SQL activity to a PL/SQL object.
- Per-execution values are averages derived from cumulative statistics.
- Complete fetch behavior was not independently verified for every execution.
- The SQL text preview may be truncated and contains normalized whitespace.
- Exact program-line associations were not independently validated.
- No detailed execution-plan investigation was performed for the three captured statements as part of this assessment.
- Production-scale throughput and concurrency behavior were not measured.
- No controlled before-and-after tuning benchmark was performed.

Consequently, this assessment does not claim that:

- every package has been performance-tested under production load;
- every trigger has been measured independently;
- every SQL statement executed by the application was captured;
- the existing execution plans are optimal;
- current execution times represent future production performance;
- the database is free from all performance problems;
- no future tuning opportunity can exist.

The conclusion is narrower: the collected evidence does not currently justify a PL/SQL performance-related change.

## Future Review Triggers

A new PL/SQL performance investigation would be justified if future evidence shows one or more of the following:

- sustained increases in elapsed time per execution;
- consistently high buffer gets for frequently executed SQL;
- significant physical I/O for frequently executed SQL;
- sustained User I/O wait-time increases;
- abnormal parse activity;
- repeated cursor reloads or invalidations;
- excessive child cursor growth;
- measurable blocking or concurrency waits;
- material execution-plan changes associated with performance degradation;
- production workload behavior materially different from the reviewed test workload.

If further investigation becomes necessary, the customer summary statement associated with SQL ID `8tpy72tv5th9d` provides an initial reference candidate from this assessment.

Any future tuning action should be supported by current runtime evidence, business requirements, and relevant execution-plan analysis.

## Script Validation

Both PL/SQL performance review scripts were successfully executed using Oracle SQL Developer.

| Script | Validated Queries | Result |
|---|---:|---|
| 01_PLSQL_Runtime_Inventory.sql | 6 | Successful |
| 02_PLSQL_SQL_Activity_Review.sql | 5 | Successful |

The SQL activity review was consolidated from seven queries into five to remove redundant reporting while preserving its primary analysis capabilities.

The final script provides:

1. Capture scope.
2. Shared SQL area coverage.
3. Object-level SQL activity.
4. Statement-level resource consumption.
5. Cursor load and invalidation review.

The statement-level report returns up to 25 child cursors, ranked by total elapsed time by default.

An alternative logical I/O ranking can be obtained by changing the primary ordering to buffer gets before rerunning the query.

The final execution returned only three cursor records. The row-limit behavior with more than 25 matching cursors and the alternative ranking were not separately tested.

A positive reload or invalidation scenario was not deliberately generated.

These limitations do not affect the successful execution of the scripts under the reviewed conditions.

## Final Conclusion

The PL/SQL performance review established a valid compilation and configuration baseline and documented measurable SQL runtime activity within the available shared SQL area.

The final captured workload identified the customer summary statement as the primary relative investigation candidate, but the collected measurements do not establish a performance bottleneck requiring immediate intervention.

The project therefore retains the existing package, trigger, index, and compiler configuration.

**Final assessment: No code, index, or database configuration change is justified by the collected runtime evidence at this stage.**

This conclusion preserves the existing application behavior while documenting a measured, evidence-driven PL/SQL performance review and its limitations.
