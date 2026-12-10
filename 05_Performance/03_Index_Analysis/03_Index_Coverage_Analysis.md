
# Index Coverage Analysis

## Overview

This document evaluates schema-level index coverage across primary keys, unique constraints, foreign keys, function-based indexes, and application-defined indexes.

The primary objective is to determine whether foreign-key columns are supported by the leading columns of eligible indexes.

The numerical results presented in this document represent the original analysis snapshot. Current results may differ as the schema and index inventory evolve.

No index, constraint, statistics, or database object was modified during this analysis.

---
## Analysis Method

Index and constraint metadata were collected from:

- `USER_INDEXES`
- `USER_IND_COLUMNS`
- `USER_CONSTRAINTS`
- `USER_CONS_COLUMNS`

The original analysis used ordered column-list matching to evaluate foreign-key coverage.

The revised analysis script uses direct column matching and requires all foreign-key columns to appear within the leading N index columns, where N is the number of foreign-key columns.

The order of foreign-key columns within the leading index columns does not have to match the constraint column order.

The revised foreign-key coverage analysis is limited to:

- NORMAL and FUNCTION-BASED NORMAL indexes
- Valid indexes
- Visible indexes
- Non-partitioned indexes
- Enabled function-based indexes

Invisible, partitioned, and other index types are outside the defined foreign-key coverage scope and may require separate evaluation.

Both the coverage summary and coverage details queries use the same index eligibility and column-matching criteria.

Constraint counts include enabled and disabled constraints.

LOB and `IOT - TOP` indexes are excluded from the application index analysis. Oracle-managed LOB indexes are reported separately.

---
## Environment

| Component | Value |
|---|---|
| Database | Oracle AI Database 26ai |
| Database Version | 23.26.1.0.0 |
| Schema | `BANKING_DB` |

---
## Index Coverage Summary

The following results represent the original analysis snapshot.

| Category | Count |
|---|---:|
| Primary Key Constraints | 26 |
| Unique Constraints | 26 |
| Foreign Key Constraints | 28 |
| Function-Based Application Indexes | 1 |
| Bitmap Application Indexes | 0 |
| Application / Constraint Indexes | 81 |
| Oracle-Managed LOB Indexes | 8 |
| All `USER_INDEXES` Rows | 89 |

At the time of the original analysis, the schema contained 81 indexes relevant to application and constraint analysis. The additional eight indexes were Oracle-managed LOB indexes.

Function-based and bitmap index categories are included within the application index inventory and may overlap.

---
## Foreign-Key Coverage Summary

| Metric | Value |
|---|---:|
| Foreign Keys | 28 |
| Covered Foreign Keys | 28 |
| Uncovered Foreign Keys | 0 |
| Coverage Rate | 100% |

All foreign-key constraints satisfied the leading-column matching criteria at the time of the original analysis.

The coverage rate represents structural index coverage within the defined analysis scope. It is not a query performance metric.

---
## Coverage Examples

| Table | Foreign Key | Foreign-Key Column | Covering Index |
|---|---|---|---|
| `ACCOUNTS` | `FK_ACC_CUSTOMER` | `CUSTOMER_ID` | `IDX_ACCOUNTS_CUSTOMER_ID` |
| `ACCOUNTS` | `FK_ACC_BRANCH` | `BRANCH_ID` | `IDX_ACCOUNTS_BRANCH_ID` |
| `BENEFICIARIES` | `FK_BENEF_CUSTOMER` | `CUSTOMER_ID` | `IDX_BENEF_CUSTOMER_ID` |
| `CARDS` | `FK_CARD_ACCOUNT` | `ACCOUNT_ID` | `IDX_CARDS_ACCOUNT_ID` |
| `TRANSACTIONS` | `FK_TR_SOURCE` | `SOURCE_ACCOUNT_ID` | `IDX_TR_SOURCE_ACCOUNT_ID` |
| `TRANSACTIONS` | `FK_TR_TARGET` | `TARGET_ACCOUNT_ID` | `IDX_TR_TARGET_ACCOUNT_ID` |
| `TRANSACTION_STATUS_HISTORY` | `FK_TRX_STATUS_HIST_TRANSACTION` | `TRANSACTION_ID` | `IDX_TRX_STATUS_HIST_TRANSACTION` |

Primary-key and unique indexes may also provide foreign-key coverage when their leading columns contain all foreign-key columns.

The `COVERING_INDEX` column displays one representative matching index for each covered foreign key. It does not necessarily identify the only matching index or the most efficient index.

---
## Index Structure Summary

| Index Width | Count |
|---|---:|
| Single-Column Indexes | 73 |
| Two-Column Indexes | 4 |
| Three-Column Indexes | 4 |
| Total | 81 |

The original analysis identified a predominance of single-column indexes supporting primary keys, unique keys, and foreign-key access paths.

Composite indexes are used where business uniqueness or reporting requirements involve multiple columns.

For function-based indexes, the index width represents the number of index column metadata entries, including expression-based index columns.

Index width alone is insufficient to determine whether an index is redundant or inefficient.

---
## Function-Based Index

The schema contains one function-based index:

```text
UQ_CUSTOMER_PRIMARY_CONTACT
```

This index contains three indexed expressions or columns and supports the business rule governing primary customer contact records.

Its presence is intentional and consistent with the schema design.

---
## Foreign-Key Indexing Assessment

Foreign-key indexes are not mandatory for Oracle constraint enforcement.

However, they can provide important operational benefits:

- Faster child-row lookup
- More efficient joins and filtering
- Improved parent-key update and delete behavior
- Reduced child-table locking risk during parent-key modifications
- Better support for reporting and transactional queries

The original analysis reported 100% foreign-key leading-column coverage.

However, structural index coverage does not guarantee that the optimizer will use an index for every query.

An uncovered foreign key does not automatically require a new index. Index creation decisions should consider table size, workload characteristics, execution plans, and locking requirements.

---
## Optimization Decision

The following assessment is based on the original analysis snapshot and its defined scope.

| Item | Decision |
|---|---|
| Primary-Key Constraints | Counted |
| Unique Constraints | Counted |
| Foreign-Key Leading-Column Coverage | Complete in original snapshot |
| Missing Foreign-Key Indexes | None identified in original snapshot |
| Additional Foreign-Key Indexes Required | No evidence identified |
| Bitmap Indexes Required | No evidence identified |
| Index Redesign Required | No evidence identified |
| Oracle-Managed LOB Indexes | Excluded from Application Review |

Primary-key and unique-constraint counts do not independently verify their supporting index coverage.

---
## Conclusion

The original Oracle Banking Database index coverage analysis reported leading-column matches for all 28 foreign-key constraints.

The schema includes single-column, composite, unique, non-unique, and function-based indexes supporting different application and constraint requirements.

The revised analysis script improves foreign-key coverage evaluation through direct column matching, consistent coverage criteria, and explicit index eligibility checks.

Structural index coverage provides useful evidence for evaluating schema design but does not independently establish query performance or justify index creation, removal, or redesign.

Current coverage results should be obtained by executing the revised analysis script against the current schema.
