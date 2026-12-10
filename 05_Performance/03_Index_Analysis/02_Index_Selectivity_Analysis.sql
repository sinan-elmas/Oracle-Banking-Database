
-- ============================================================================
-- Oracle Banking Database
-- Module       : Performance / Index Analysis
-- Script       : 02_Index_Selectivity_Analysis.sql
-- Purpose      : Review index selectivity and optimizer statistics
-- Scope        : Application and constraint indexes
-- Safety       : Read-only
-- Database     : Oracle AI Database 26ai Enterprise Edition
-- Version      : 23.26.1.0.0
-- Schema       : BANKING_DB
-- ============================================================================
--
-- Purpose
-- -------
-- 1. Review index selectivity and optimizer statistics.
-- 2. Compare index clustering factors with table blocks and row counts.
-- 3. Categorize indexes according to their calculated selectivity ratios.
--
-- Usage
-- -----
-- Connect as BANKING_DB and execute each query separately, or run the
-- complete script using a compatible Oracle SQL client.
--
-- Important Notes
-- ---------------
-- - LOB and IOT - TOP indexes are excluded from this analysis.
--
-- - NUM_ROWS, BLOCKS, DISTINCT_KEYS, LEAF_BLOCKS, and CLUSTERING_FACTOR
--   are optimizer statistics and may not reflect the current data state.
--
-- - SELECTIVITY_PERCENT is calculated as:
--
--       DISTINCT_KEYS / TABLE_NUM_ROWS * 100
--
-- - This ratio measures index key diversity relative to the table row
--   count. It does not represent the predicate selectivity of a specific
--   SQL statement.
--
-- - Composite index statistics describe distinct key combinations,
--   rather than the distinct values of individual index columns.
--
-- - NULL values, data distribution, and stale statistics may affect
--   the interpretation of the calculated selectivity ratio.
--
-- - Selectivity categories use the following analytical thresholds:
--
--       HIGH SELECTIVITY   : >= 90%
--       MEDIUM SELECTIVITY : >= 10% and < 90%
--       LOW SELECTIVITY    : < 10%
--
--   These thresholds are analytical conventions used by this script,
--   not official Oracle Optimizer index selection thresholds.
--
-- - STATISTICS UNAVAILABLE indicates that the selectivity ratio cannot
--   be calculated due to missing statistics or a zero table row count.
--
-- - High selectivity does not guarantee efficient index access.
--
-- - Low selectivity does not automatically indicate an unnecessary
--   index. Foreign-key and lookup indexes may remain beneficial.
--
-- - CLUSTERING_FACTOR should be evaluated relative to TABLE_BLOCKS
--   and NUM_ROWS.
--
-- - A clustering factor closer to the table block count generally
--   indicates better alignment between index key order and table
--   row placement.
--
-- - A clustering factor closer to the table row count may increase
--   the cost of accessing multiple table rows through index ROWIDs.
--
-- - A high clustering factor alone does not justify an index rebuild.
--
-- - Index optimization decisions require additional evidence from
--   execution plans, predicates, statistics, and actual workloads.
--
-- - No index or optimizer statistic is modified by this script.
--
-- ============================================================================

SET PAGESIZE 500
SET LINESIZE 260
SET FEEDBACK ON
SET VERIFY OFF
SET HEADING ON
SET TRIMSPOOL ON
SET TAB OFF
SET SQLBLANKLINES ON

PROMPT
PROMPT ================================================================================
PROMPT INDEX SELECTIVITY ANALYSIS
PROMPT ================================================================================
PROMPT

SELECT
    idx.table_name,
    idx.index_name,
    idx.uniqueness,
    idx.status,
    tbl.num_rows,
    tbl.blocks AS table_blocks,
    idx.distinct_keys,
    idx.leaf_blocks,
    idx.clustering_factor,

    ROUND(
        idx.distinct_keys * 100
        / NULLIF(tbl.num_rows, 0),
        4
    ) AS selectivity_percent

FROM user_indexes idx

JOIN user_tables tbl
  ON tbl.table_name = idx.table_name

WHERE idx.index_type NOT IN
      (
          'LOB',
          'IOT - TOP'
      )

ORDER BY
    selectivity_percent DESC NULLS LAST,
    idx.table_name,
    idx.index_name;

PROMPT
PROMPT ================================================================================
PROMPT INDEX CATEGORY SUMMARY
PROMPT ================================================================================
PROMPT

WITH index_stats AS
(
    SELECT
        ROUND(
            idx.distinct_keys * 100
            / NULLIF(tbl.num_rows, 0),
            4
        ) AS selectivity_percent

    FROM user_indexes idx

    JOIN user_tables tbl
      ON tbl.table_name = idx.table_name

    WHERE idx.index_type NOT IN
          (
              'LOB',
              'IOT - TOP'
          )
),
categorized_indexes AS
(
    SELECT
        CASE
            WHEN selectivity_percent IS NULL
                THEN 'STATISTICS UNAVAILABLE'

            WHEN selectivity_percent >= 90
                THEN 'HIGH SELECTIVITY'

            WHEN selectivity_percent >= 10
                THEN 'MEDIUM SELECTIVITY'

            ELSE 'LOW SELECTIVITY'
        END AS selectivity_category

    FROM index_stats
)
SELECT
    selectivity_category,
    COUNT(*) AS index_count

FROM categorized_indexes

GROUP BY
    selectivity_category

ORDER BY
    CASE selectivity_category
        WHEN 'HIGH SELECTIVITY'       THEN 1
        WHEN 'MEDIUM SELECTIVITY'     THEN 2
        WHEN 'LOW SELECTIVITY'        THEN 3
        WHEN 'STATISTICS UNAVAILABLE' THEN 4
        ELSE 5
    END;

PROMPT
PROMPT End of index selectivity analysis.
