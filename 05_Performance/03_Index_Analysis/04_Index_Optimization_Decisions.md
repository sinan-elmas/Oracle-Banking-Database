
# Index Optimization Decisions

## Overview

This document consolidates the findings from the index optimization analysis performed for the Oracle Banking Database project.

The review combines evidence from:

- Index usage observations
- Index selectivity statistics
- Foreign-key leading-column coverage
- Execution plan behavior
- Reporting workload characteristics

The purpose is to document whether any index should be added, redesigned, monitored further, or considered for removal.

No index was created, altered, disabled, monitored, rebuilt, or dropped during this review.

---
## Analysis Inputs

The final decisions are based on the following documents:

- `01_Index_Usage_Evidence.md`
- `02_Index_Selectivity_Analysis.md`
- `03_Index_Coverage_Analysis.md`
- Execution plan analyses for Reports 01–15

These analyses provide complementary evidence and should not be interpreted independently.

The execution plan documentation includes the original analyses for Reports 01–15. Subsequent execution plan revalidation was limited to Reports 01–03.

The numerical results presented in this document represent the original analysis snapshot unless otherwise stated. Current results may differ as the schema, statistics, shared pool, and workload evolve.

---
## Historical Index Landscape

| Metric | Value |
|---|---:|
| Application / Constraint Indexes | 81 |
| Oracle-Managed LOB Indexes | 8 |
| Primary Key Constraints | 26 |
| Unique Constraints | 26 |
| Foreign Key Constraints | 28 |
| Function-Based Indexes | 1 |
| Bitmap Indexes | 0 |
| Foreign-Key Coverage | 100% |

The original analysis reported complete foreign-key leading-column coverage within its defined matching criteria.

These results represent a historical snapshot and do not guarantee complete coverage in the current schema.

---
## Usage Evidence Assessment

Eighteen indexes were referenced in execution plans available in the shared pool at the time of the original analysis.

The observed indexes include:

- Primary-key indexes
- Unique indexes
- Foreign-key indexes
- Customer relationship indexes
- Account relationship indexes
- Transaction relationship indexes

The observed index references were associated with access paths involving:

- Currency lookup
- Account lookup
- Customer-based account access
- Branch-based account access
- Transaction type and channel lookup
- Source-account transaction access

Cached execution plan references provide evidence of optimizer access path selection but do not independently prove that every referenced index operation was executed.

The number of observed plan references does not represent actual index usage frequency.

Indexes not observed in the shared pool cannot be classified as unused.

The shared pool represents only a temporary subset of workload history and may change after cursor aging, instance restart, or shared-pool flush.

---
## Selectivity Assessment

The schema contains a mix of high-, medium-, and low-selectivity indexes.

The calculated index selectivity ratio represents distinct index keys relative to the table row count. It does not represent the predicate selectivity of a specific SQL statement.

The selectivity categories used in this analysis are analytical conventions rather than official Oracle Optimizer index selection thresholds.

### High-Selectivity Indexes

Primary-key and unique indexes commonly exhibit high selectivity and may support:

- Point lookups
- Constraint enforcement
- Unique business-key access
- Selective joins

Non-unique indexes may also exhibit high selectivity when their collected statistics indicate a high proportion of distinct keys.

High selectivity alone does not guarantee efficient access for every query.

No evidence supporting the removal or redesign of these indexes was identified within the scope of this analysis.

### Medium-Selectivity Indexes

Customer, account, address, and beneficiary relationship indexes exhibit moderate selectivity.

Examples include:

- `IDX_ACCOUNTS_CUSTOMER_ID`
- `IDX_ADDR_CUSTOMER_ID`
- `IDX_BENEF_CUSTOMER_ID`
- `IDX_BENEF_ACCOUNT_ID`
- `IDX_CC_CUSTOMER_ID`

These indexes may support customer-centric joins, filtering, and reporting access paths depending on query predicates, data distribution, and access costs.

No index removal or redesign is recommended solely on the basis of these selectivity ratios.

### Low-Selectivity Indexes

Indexes on columns such as transaction channel, transaction type, currency, and account type naturally have low selectivity.

Examples include:

- `IDX_TR_CHANNEL_ID`
- `IDX_TR_TYPE_ID`
- `IDX_TR_CURRENCY_ID`
- `IDX_ACCOUNTS_TYPE_ID`
- `IDX_ACCOUNTS_CURRENCY_ID`

Low selectivity alone is not evidence that these indexes are unnecessary.

They may still support:

- Foreign-key joins
- Selective transactional queries
- Referential operations
- Index-only scans
- Future workload patterns

No low-selectivity index is recommended for removal solely because of its selectivity ratio.

### Clustering Factor

Clustering factor should be evaluated relative to the table block count and table row count.

A high clustering factor may increase the cost of accessing multiple table rows through index ROWIDs.

However, a high clustering factor alone does not justify an index rebuild because rebuilding an index does not change the physical placement of table rows.

Index selectivity, clustering factor, and leaf block statistics should be evaluated together with actual execution plans and representative workloads.

---
## Foreign-Key Coverage Assessment

The original analysis reported leading-column coverage for all 28 foreign-key constraints using ordered column-list matching.

The revised coverage analysis requires all foreign-key columns to appear within the leading N index columns, where N is the number of foreign-key columns.

The order of foreign-key columns within the leading index columns does not have to match the constraint column order.

The revised analysis is limited to valid, visible, non-partitioned NORMAL and FUNCTION-BASED NORMAL indexes, excluding disabled function-based indexes.

Invisible, partitioned, and other index types are outside the defined coverage scope and may require separate evaluation.

Foreign-key indexes may provide support for:

- Child-row lookup
- Join performance
- Parent-key update and delete operations
- Reduced child-table locking risk
- Referential workload scalability

Foreign-key coverage does not guarantee index usage for every SQL statement.

An uncovered foreign key does not automatically require a new index. Table size, workload characteristics, execution plans, and locking requirements should be evaluated before index creation.

No additional foreign-key index is recommended solely on the basis of the collected structural coverage evidence.

---
## Execution Plan Evidence

Execution plan analysis for Reports 01–15 documented the access paths selected by the Oracle Optimizer for the reporting workload.

Observed access paths included:

- `INDEX UNIQUE SCAN`
- `INDEX RANGE SCAN`
- `INDEX FAST FULL SCAN`

Oracle also selected full table scans for reporting queries that processed large portions of the underlying tables.

Examples included analytical queries involving:

- Most successful transactions
- Complete customer populations
- Complete account portfolios
- Monthly and branch-level aggregation
- `PIVOT`, `ROLLUP`, and `GROUPING SETS`

Full table scans may be more efficient than index-based table access when a query processes a large portion of a table.

The presence of a full table scan does not independently establish a missing index or a performance problem.

Similarly, the presence of an index access path does not independently establish a measurable performance improvement over alternative access paths.

Such conclusions require controlled comparisons using execution plans and runtime metrics.

---
## Additional Index Decision

| Candidate Area | Decision | Reason |
|---|---|---|
| Customer reporting | No new index recommended | Existing customer relationship indexes provide candidate access paths |
| Account reporting | No new index recommended | Customer, branch, currency, and type indexes already exist |
| Transaction reporting | No new index recommended | Broad analytical scans do not independently justify additional indexes |
| Exchange-rate lookup | No new index recommended | No demonstrated index-related performance problem |
| Branch reporting | No new index recommended | Existing branch and account indexes provide relevant access paths |
| Foreign-key columns | No new index recommended | Structural coverage alone does not justify index creation |
| Dashboard queries | No new index recommended | No demonstrated benefit from an additional index |

No additional index is justified by the available evidence within the scope of this review.

Further index creation decisions should be supported by representative workloads and controlled performance comparisons.

---
## Index Removal Decision

No index is recommended for removal.

Reasons include:

- Shared-pool evidence is not a complete workload history.
- Several indexes support constraints.
- Several indexes provide foreign-key coverage.
- Low selectivity does not prove lack of value.
- Some indexes may support transactional SQL not included in the reporting workload.
- No representative long-term monitoring period has been completed.
- No index has been tested using invisibility or controlled workload comparison.

Removing an index without stronger evidence would introduce unnecessary operational risk.

---
## Index Redesign Decision

No evidence requiring immediate index redesign was identified.

The existing index inventory includes structures associated with:

- Constraint requirements
- Foreign-key access paths
- Customer-centric reporting
- Account-centric reporting
- Transaction relationships
- Observed optimizer access paths

Indexes with overlapping leading columns may be considered for further evaluation.

However, leading-column overlap alone does not prove that an index is redundant.

Index width, uniqueness, constraint dependencies, clustering factor, leaf blocks, and actual workload behavior should be evaluated before index redesign or removal.

Composite indexes should not be introduced without a demonstrated workload benefit because they may:

- Increase DML cost
- Increase storage usage
- Duplicate existing indexes
- Add maintenance overhead
- Provide no benefit for broad analytical scans

---
## Monitoring Recommendations

The following actions may be considered in a future production-like workload:

1. Observe index usage over a representative business period.

2. Review AWR and ASH data where licensed and available.

3. Compare top SQL access paths and runtime metrics over time.

4. Evaluate constraint dependencies and foreign-key coverage before testing questionable indexes as invisible in a controlled environment.

5. Measure DML overhead before adding composite indexes.

6. Reassess indexes after significant data growth or workload change.

7. Review missing or stale optimizer statistics and investigate significant cardinality estimation errors.

Invisible indexes remain physically present and continue to be maintained during DML operations.

An invisible index test may help evaluate changes in optimizer access paths, but it does not simulate all effects of dropping an index.

These are future validation steps, not current optimization requirements.

---
## Final Decisions

| Item | Decision |
|---|---|
| Add New Indexes | No evidence identified |
| Remove Existing Indexes | No evidence identified |
| Redesign Existing Indexes | No evidence identified |
| Rebuild Indexes | No evidence identified |
| Gather Additional Index Statistics | Requirement not established |
| Foreign-Key Index Remediation | Requirement not established |
| Continue Monitoring | Recommended |
| Current Index Strategy | Retain pending further evidence |

These decisions are limited to the available analysis evidence and do not establish that the existing index configuration is optimal for every workload.

---
## Conclusion

The Oracle Banking Database index analysis provides complementary evidence regarding index observations, key diversity, clustering characteristics, foreign-key coverage, and optimizer access paths.

The existing index inventory includes structures that may support constraints, joins, foreign-key access paths, selective lookups, and analytical reporting.

Execution plan evidence documents the optimizer's selection of both index access paths and full table scans for the observed reporting workload.

No evidence requiring immediate index creation, removal, rebuild, or redesign was identified within the scope of this review.

The final optimization decision is to retain the existing index structure and continue evidence-based monitoring as workload volume, data distribution, and usage patterns evolve.

Future optimization decisions should be supported by representative workload analysis, actual execution plans, runtime metrics, and controlled performance comparisons.
