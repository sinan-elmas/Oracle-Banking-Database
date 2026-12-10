
# Index Selectivity Analysis

## Overview

This document evaluates index selectivity using Oracle optimizer statistics.

The objective is to understand index key diversity and how index statistics may influence Oracle's choice between index access and full table scans.

The calculated index selectivity ratio represents distinct index keys relative to the table row count. It does not represent the predicate selectivity of a specific SQL statement.

The analysis is based on optimizer statistics collected for the current schema.

No indexes, statistics, or database objects were modified during this analysis.

---
## Analysis Method

Index and table statistics were collected from the Oracle data dictionary using `USER_INDEXES` and `USER_TABLES`.

The following attributes were reviewed:

- Number of Rows
- Table Blocks
- Distinct Keys
- Leaf Blocks
- Clustering Factor
- Selectivity Percentage

Selectivity percentage is calculated as:

`DISTINCT_KEYS / TABLE_NUM_ROWS * 100`

The calculated ratio is based on optimizer statistics and may not reflect the current data state.

LOB indexes and indexes of type `IOT - TOP` were excluded from this analysis.

---
## Environment

| Component | Value |
|---|---|
| Database | Oracle AI Database 26ai |
| Database Version | 23.26.1.0.0 |
| Schema | `BANKING_DB` |

---
## General Observations

The analysis classifies indexes according to their calculated selectivity ratios.

| Selectivity Range | Category |
|---|---|
| 90% and above | HIGH SELECTIVITY |
| 10% and above, below 90% | MEDIUM SELECTIVITY |
| Below 10% | LOW SELECTIVITY |
| NULL | STATISTICS UNAVAILABLE |

These thresholds are analytical conventions used by this script and are not official Oracle Optimizer index selection thresholds.

### High Selectivity

Primary-key and unique-key indexes commonly exhibit high selectivity because their key values are generally distinct.

Typical examples include:

- Primary keys
- Unique business keys
- Customer identifiers
- Account identifiers
- Transaction identifiers

These indexes can provide efficient access paths for selective point lookups.

A non-unique index may also exhibit 100% selectivity when its collected statistics indicate that the number of distinct keys equals the table row count.

High selectivity alone does not guarantee efficient index access for every query.

---
### Medium Selectivity

Several foreign-key and business relationship indexes demonstrate moderate selectivity.

Examples include:

| Index | Selectivity |
|---|---:|
| IDX_BENEF_ACCOUNT_ID | 70.39% |
| IDX_ADDR_CUSTOMER_ID | 69.96% |
| IDX_BENEF_CUSTOMER_ID | 61.78% |
| IDX_ACCOUNTS_CUSTOMER_ID | 47.62% |
| IDX_CC_CUSTOMER_ID | 43.76% |

These indexes may support join operations and customer-oriented reporting queries, depending on query predicates, data distribution, and access costs.

---
### Low Selectivity

Several lookup indexes naturally exhibit low selectivity because they reference columns with only a few distinct values.

Examples include:

| Index | Selectivity |
|---|---:|
| IDX_TR_CHANNEL_ID | 0.0025% |
| IDX_TR_TYPE_ID | 0.0030% |
| IDX_TR_CURRENCY_ID | 0.0040% |
| IDX_ACCOUNTS_TYPE_ID | 0.0238% |
| IDX_ACCOUNTS_CURRENCY_ID | 0.0381% |

Low selectivity alone does not indicate an incorrect index design. These columns intentionally contain a small number of distinct values and may participate in joins, grouping, and filtering.

Foreign-key indexes may also provide benefits beyond selective data retrieval.

---
### Statistics Unavailable

Indexes for which the selectivity ratio cannot be calculated are classified as `STATISTICS UNAVAILABLE`.

This category may include:

- Missing table row count statistics
- Missing index distinct key statistics
- Tables with a recorded row count of zero

This classification does not necessarily indicate a statistics problem or an immediate requirement to gather statistics.

---
## Clustering Factor Review

Clustering factor describes the relationship between index key order and table row placement.

It should be evaluated relative to the table block count and table row count.

- A clustering factor closer to the table block count generally indicates better alignment between index key order and table row placement.
- A clustering factor closer to the table row count indicates that rows are more dispersed relative to index key order.
- A higher clustering factor may increase the cost of accessing multiple table rows through index ROWIDs.

The collected statistics show that indexes on the same table may have significantly different clustering factors.

A high clustering factor does not automatically indicate an indexing problem and is not sufficient justification for an index rebuild.

---
## Optimizer Perspective

The collected statistics provide context for understanding optimizer decisions observed during the execution plan analyses.

- High-selectivity indexes may support efficient selective lookups.
- Medium-selectivity indexes may support join operations and filtering.
- Low-selectivity indexes may be bypassed in favor of Full Table Scans when large portions of a table are processed.
- Full Table Scan may be the optimal choice for analytical reports that read most rows from large tables.

Oracle evaluates predicate selectivity, cardinality, clustering factor, index statistics, table statistics, and access costs when selecting an execution plan.

The selectivity categories defined in this analysis do not directly determine optimizer access path selection.

---
## Optimization Decision

| Item | Decision |
|---|---|
| Index Statistics Available | Available for most indexes |
| High Selectivity Indexes | Present |
| Medium Selectivity Indexes | Present |
| Low Selectivity Indexes | Expected |
| Additional Indexes Required | No evidence identified |
| Index Redesign Required | No evidence identified |
| Index Rebuild Required | No evidence identified |
| Statistics Issues Detected | Not confirmed |

---
## Conclusion

The collected index statistics provide an overview of index key diversity and clustering characteristics across the Oracle Banking Database schema.

High-selectivity indexes may support selective access paths, while medium-selectivity indexes may support joins and reporting queries. Low-selectivity indexes can remain appropriate for reference columns with limited distinct values.

Index selectivity and clustering factor alone are insufficient to determine whether an index should be created, removed, rebuilt, or redesigned.

No evidence requiring immediate index creation, removal, rebuild, or redesign was identified within the scope of this analysis.

Further optimization decisions should be supported by actual execution plans, query predicates, optimizer statistics, and representative workloads.
