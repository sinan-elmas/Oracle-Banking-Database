# Report 01 – Customer Portfolio Summary

## Overview

This document evaluates the execution plan of the
**Customer Portfolio Summary** report using actual runtime
statistics.

The report consolidates customer accounts, balances, cards,
beneficiaries, and currency information.

No SQL logic, index, statistics, or database object was
modified during the analysis.

## Analysis Method

The report was executed with the `GATHER_PLAN_STATISTICS`
hint, and all result rows were fetched.

Cursor identification and performance metrics were collected
using:

- `02_SQL_Execution_Metrics.sql`
- `03_Actual_Execution_Plan.sql`

Fetch completion was verified using `END_OF_FETCH_COUNT`.

Because V$SQL metrics are cumulative, delta analysis was
performed to isolate the resource consumption of one
fully fetched execution.

Actual execution statistics were retrieved using:

```sql
DBMS_XPLAN.DISPLAY_CURSOR
```

with:

```text
ALLSTATS LAST +PREDICATE +ALIAS
```

The complete collection and interpretation process is
documented in `01_Execution_Plan_Methodology.md`.

## Environment

| Component | Value |
|---|---|
| Analysis Date | 2026-12-02 |
| Database | Oracle AI Database 26ai |
| Database Version | 23.26.1.0.0 |
| Schema | `BANKING_DB` |
| Environment | Docker on Windows |
| Client | Oracle SQL Developer 24.3.1.347 |

## Cursor Summary

| Metric | Value |
|---|---:|
| SQL ID | `1mh1wsmr0x0tv` |
| Child Number | 0 |
| Plan Hash Value | `4283875110` |
| Total Cursor Executions | 4 |
| Total Completed Fetches | 1 |
| Analyzed Executions | 1 |
| Returned Rows | 21,003 |
| Buffer Gets | 1,003 |
| Physical Reads | 0 |
| Elapsed Time | 0.084544 seconds |
| CPU Time | 0.072396 seconds |
| Fetch Status | Complete |

Performance metrics represent the final fully fetched
execution, calculated from cumulative V$SQL metric deltas.

The returned row count and buffer gets were also verified
against the actual execution plan.

## Execution Plan Highlights

- Hash joins were used to combine the aggregated account,
  card, beneficiary, currency, and customer result sets.

- Full table scans on `CUSTOMERS`, `ACCOUNTS`, and `CARDS`
  supported complete portfolio aggregation.

- `INDEX FAST FULL SCAN` was used on
  `UQ_BENEF_CUSTOMER_ACCOUNT` to retrieve the required
  beneficiary columns without table access.

- Oracle used an index join on `ACCOUNTS` to retrieve
  `ACCOUNT_ID` and `CURRENCY_ID` from separate indexes
  by joining their ROWIDs.

- Oracle also used an index join on `CURRENCIES` to retrieve
  `CURRENCY_ID` and `CURRENCY_CODE` without table access.

- `HASH GROUP BY` operations were used to aggregate account,
  card, and beneficiary information.

- The final `SORT ORDER BY` processed 21,003 result rows.

- All displayed plan operations had a Starts value of 1.

- No temporary-disk spill was observed in the displayed
  workarea statistics.

## Cardinality Review

| Operation | E-Rows | A-Rows |
|---|---:|---:|
| Final Result | 21,003 | 21,003 |
| Customer Full Scan | 10,003 | 10,003 |
| Account Full Scan | 21,000 | 21,001 |
| Account Aggregation | 21,000 | 21,000 |
| Card Aggregation Input | 7,866 | 7,866 |
| Card Aggregation | 7,866 | 7,866 |
| Beneficiary Join Input | 15,644 | 15,644 |
| Beneficiary Aggregation | 15,644 | 12,286 |
| Currency Index Join | 8 | 8 |

Optimizer estimates closely matched actual row counts
for most operations.

The beneficiary aggregation showed an overestimation
of approximately 27.33% relative to the actual row count.

This estimation difference did not indicate a significant
performance problem in the observed execution.

## Assessment

The full scans are appropriate because the report summarizes
complete portfolio populations rather than a selective subset.

The selected hash joins, index access paths, aggregation
operations, and final sort are suitable for the current
workload.

The index joins allowed Oracle to retrieve the required
account and currency columns without additional table access.

The fully fetched execution returned 21,003 rows using
1,003 buffer gets, with no recorded physical reads.

No significant cardinality issue, excessive repeated
operation starts, or workarea spill was identified.

The assessment applies to the observed execution and
current dataset.

## Optimization Decision

| Item | Decision |
|---|---|
| SQL Rewrite Required | No |
| Additional Index Required | No |
| Optimizer Hint Required | No |
| Statistics Collection Required | No |

The GATHER_PLAN_STATISTICS hint was used for diagnostic
purposes only, not to enforce a particular execution plan.

## Final Status

**Performance Review:** Passed

**Optimization Required:** No
