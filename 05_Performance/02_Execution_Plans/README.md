
# Execution Plan Analysis

This directory contains actual execution-plan reviews for all **15 SQL reports** in `03_SQL_Reports`.

Runtime statistics were collected with `GATHER_PLAN_STATISTICS` and reviewed through `DBMS_XPLAN.DISPLAY_CURSOR`.

## Methodology

See `01_Execution_Plan_Methodology.md` for the common collection and interpretation method.

## Reusable SQL Scripts

| Script | Purpose |
|---|---|
| `02_SQL_Execution_Metrics.sql` | Identifies SQL cursors and collects runtime performance metrics from V$SQL. |
| `03_Actual_Execution_Plan.sql` | Retrieves actual cursor execution plans and available runtime statistics through DBMS_XPLAN.DISPLAY_CURSOR. |

Both scripts are reusable across all 15 SQL reports.

The original SQL report files are maintained in `03_SQL_Reports` to avoid code duplication.

## Reports

| Report | Analysis | Status |
|---|---|---|
| 01 | Customer Portfolio Summary | Passed |
| 02 | Account Type Portfolio Analysis | Passed |
| 03 | High-Value Customers Analysis | Passed |
| 04 | Branch Performance Dashboard | Passed |
| 05 | Dormant Account Detection | Passed |
| 06 | Monthly Transaction Trend Analysis | Passed |
| 07 | Customer Transaction Activity Ranking | Passed |
| 08 | Top Transaction per Customer | Passed |
| 09 | Customer Account and IBAN Consolidation | Passed |
| 10 | Monthly Transaction Channel Pivot | Passed |
| 11 | Branch Transaction Performance Rollup | Passed |
| 12 | Transaction Type and Channel Grouping Sets | Passed |
| 13 | Executive Banking KPI Dashboard | Passed |
| 14 | Branch Portfolio and Transaction KPI Dashboard | Passed |
| 15 | Customer 360 Portfolio Dashboard | Passed |

## Revalidation Scope

Reports 01–03 were re-executed and reviewed using the standardized analysis methodology and reusable SQL scripts.

The existing performance reviews for Reports 04–15 were retained and were not re-executed during this revalidation.

The status of each report reflects its documented performance review and the workload observed at the time of analysis.

## Result

The collected plans did not justify:

- Additional indexes
- Optimizer hints
- SQL rewrites
- Additional statistics collection solely for these reports

Minor cardinality differences were documented where observed, but they did not justify a tuning change in the captured workload.

Each report-specific Markdown file contains the captured SQL ID, plan hash value, runtime metrics, plan observations, and optimization decision.

Performance conclusions apply to the observed execution, dataset, and environment.

## Safety

The analysis did not modify SQL logic, indexes, optimizer settings, application data, or database objects.

The reusable analysis scripts are read-only.
