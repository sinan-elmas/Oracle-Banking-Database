
# PL/SQL Performance Review

This directory evaluates the PL/SQL layer of the Oracle Banking Database project using runtime metadata and SQL activity currently retained in the shared SQL area.

The review follows an evidence-driven approach to identify potential performance concerns without introducing unnecessary code, index, compiler, or database configuration changes.

## Environment

| Property | Value |
|---|---|
| Database | Oracle AI Database 26ai Enterprise Edition |
| Version | 23.26.1.0.0 |
| Schema | BANKING_DB |
| Tool | Oracle SQL Developer |
| Environment | Project / Development |

## Contents

| File | Purpose |
|---|---|
| [01_PLSQL_Runtime_Inventory.sql](01_PLSQL_Runtime_Inventory.sql) | PL/SQL object inventory, compilation status, compiler settings, public subprograms, triggers, source size, and package dependencies |
| [02_PLSQL_SQL_Activity_Review.sql](02_PLSQL_SQL_Activity_Review.sql) | Shared SQL area coverage, object-level SQL activity, statement-level resource consumption, and cursor load and invalidation analysis |
| [03_PLSQL_Performance_Assessment.md](03_PLSQL_Performance_Assessment.md) | Consolidated findings, runtime evidence, limitations, and final performance assessment |

## Review Scope

### 01 - PL/SQL Runtime Inventory

The runtime inventory contains six reports covering:

1. Report scope and object counts.
2. Package compilation and compiler settings.
3. Public subprogram inventory.
4. Trigger inventory.
5. Package dependencies.
6. PL/SQL inventory summary.

The reviewed environment contains:

- 9 package specifications;
- 9 package bodies;
- 7 triggers;
- 34 public subprograms.

### 02 - PL/SQL SQL Activity Review

The SQL activity review contains five reports:

1. Capture scope.
2. Shared SQL area coverage summary.
3. Activity aggregated by PL/SQL object.
4. Top captured SQL statements by resource consumption.
5. Captured statements with loads or invalidations.

Package bodies and triggers are discovered dynamically from `USER_OBJECTS`.

SQL activity is associated with PL/SQL objects using `V$SQL.PROGRAM_ID` and `USER_OBJECTS.OBJECT_ID`, with a parsing-schema filter.

The statement-level report returns up to 25 captured child cursors, ranked by total elapsed time by default.

Logical I/O ranking can be obtained by changing the primary ordering to buffer gets and rerunning the query.

## Execution

### Prerequisites

- The BANKING_DB schema and its PL/SQL objects must be deployed.
- The connected user must have access to `V$SQL`, through `SELECT` on `V_$SQL` or equivalent privileges.

### Execution Order

Connect as `BANKING_DB` in Oracle SQL Developer and execute the following scripts using Run Script (F5):

1. `01_PLSQL_Runtime_Inventory.sql`
2. `02_PLSQL_SQL_Activity_Review.sql`

Review the collected results together with `03_PLSQL_Performance_Assessment.md`.

The scripts do not generate application workloads. Meaningful SQL activity results depend on cursor records currently available in the shared SQL area.

## Review Results

### Runtime Inventory

Validation date: 12 December 2026.

| Metric | Result |
|---|---:|
| Reviewed PL/SQL objects | 25 |
| Valid PL/SQL objects | 25 |
| Enabled triggers | 7 |
| Compilation errors | 0 |
| Low optimization level objects | 0 |
| Debug-enabled objects | 0 |
| Inventory checks | 10/10 PASS |

### SQL Activity

Validation date: 13 December 2026.

| Metric | Result |
|---|---:|
| Reviewed runtime objects | 16 |
| Captured runtime objects | 3 |
| Runtime objects without capture | 13 |
| Capture coverage | 18.75% |
| Distinct SQL IDs | 3 |
| Child cursors | 3 |
| Captured SQL executions | 30 |
| Reload or invalidation review candidates | 0 |

The final snapshot contained SQL activity associated with:

- `PKG_CUSTOMER_MANAGEMENT`
- `PKG_ACCOUNT_MANAGEMENT`
- `PKG_TRANSACTION_MANAGEMENT`

The customer summary statement recorded the highest total elapsed time and I/O consumption within the captured workload.

The available evidence identifies a relative investigation priority but does not establish a performance bottleneck requiring immediate intervention.

### Script Validation

Both SQL scripts were successfully executed in the reviewed environment.

| Script | Queries | Result |
|---|---:|---|
| PL/SQL Runtime Inventory | 6 | Successful |
| PL/SQL SQL Activity Review | 5 | Successful |
| Total | 11 | Successful |

Detailed measurements, interpretation, and validation limitations are documented in the performance assessment.

## Limitations

- `V$SQL` represents currently retained SQL cursor statistics, not a permanent workload history.
- Missing cursor records do not prove that a PL/SQL object has never executed.
- Captured statistics are cumulative for each child cursor.
- SQL execution counts do not represent PL/SQL subprogram invocation counts.
- Object-level SQL metrics do not represent complete PL/SQL execution times.
- Program association does not provide complete or exclusive runtime attribution.
- The reviewed workload does not represent sustained production conditions.
- Results may change as cursor records enter or leave the shared SQL area.

The review does not establish that all PL/SQL operations or execution plans are optimal.

## Decision

The collected evidence does not justify PL/SQL rewrites, trigger modifications, index changes, compiler-setting changes, optimizer hints, or database configuration changes solely for this review.

The existing implementation is retained.

Future tuning decisions should be supported by current runtime measurements, workload requirements, and relevant execution-plan analysis.

## Safety

Both SQL scripts are read-only.

They do not:

- execute application procedures or functions;
- recompile PL/SQL objects;
- flush the shared pool or cursors;
- gather optimizer statistics;
- create, modify, or remove database objects;
- modify application data;
- change compiler settings or instance parameters.
