
-- ============================================================================
-- Oracle Banking Database
-- Module       : Performance / Index Analysis
-- Script       : 03_Index_Coverage_Analysis.sql
-- Purpose      : Review constraint coverage and application index structures
-- Scope        : Application and constraint indexes
-- Safety       : Read-only
-- Database     : Oracle AI Database 26ai Enterprise Edition
-- Version      : 23.26.1.0.0
-- Schema       : BANKING_DB
-- ============================================================================
--
-- Purpose
-- -------
-- 1. Summarize constraint and application index inventories.
-- 2. Calculate foreign-key leading-column index coverage.
-- 3. Identify covered and uncovered foreign-key constraints.
-- 4. Review single-column and composite index structures.
--
-- Usage
-- -----
-- Connect as BANKING_DB and execute each query separately, or run the
-- complete script using a compatible Oracle SQL client.
--
-- Important Notes
-- ---------------
-- - LOB and IOT - TOP indexes are excluded from application index
--   analysis.
--
-- - Constraint counts include all primary-key, unique, and foreign-key
--   constraints, regardless of their enabled or disabled status.
--
-- - Function-based and bitmap index categories may overlap.
--
-- - Oracle does not automatically create indexes for foreign-key
--   constraints.
--
-- - Foreign-key coverage requires all foreign-key columns to appear
--   within the leading N index columns, where N is the number of
--   foreign-key columns.
--
-- - The order of foreign-key columns within the leading index columns
--   does not have to match the constraint column order.
--
-- - Foreign-key coverage analysis is limited to valid, visible,
--   non-partitioned NORMAL and FUNCTION-BASED NORMAL indexes.
--
-- - Disabled function-based indexes are excluded from foreign-key
--   coverage analysis.
--
-- - Invisible, partitioned, and other index types are outside the
--   foreign-key coverage scope and may require separate analysis.
--
-- - Both coverage queries use the same index eligibility and
--   column-matching criteria.
--
-- - Coverage percentage measures structural index coverage within
--   the defined scope. It is not a query performance metric.
--
-- - COVERING_INDEX displays one representative matching index.
--   It does not identify the most efficient index.
--
-- - Foreign-key indexes may improve join and filtering performance
--   and reduce child-table locking during parent-key updates
--   and parent-row deletes.
--
-- - An uncovered foreign key does not automatically require a new
--   index. Workload and locking requirements should be evaluated.
--
-- - NUMBER_OF_COLUMNS represents the number of index column metadata
--   entries, including expression-based index columns.
--
-- - No indexes, constraints, statistics, or database objects are
--   modified by this script.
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
PROMPT INDEX COVERAGE SUMMARY
PROMPT ================================================================================
PROMPT

WITH application_indexes AS
(
    SELECT
        index_type
    FROM user_indexes
    WHERE index_type NOT IN ('LOB', 'IOT - TOP')
),
constraint_summary AS
(
    SELECT
        COUNT(CASE WHEN constraint_type = 'P' THEN 1 END) AS pk_count,
        COUNT(CASE WHEN constraint_type = 'U' THEN 1 END) AS uk_count,
        COUNT(CASE WHEN constraint_type = 'R' THEN 1 END) AS fk_count
    FROM user_constraints
),
index_summary AS
(
    SELECT
        COUNT(*) AS application_indexes,

        COUNT(
            CASE
                WHEN index_type LIKE 'FUNCTION%'
                THEN 1
            END
        ) AS function_indexes,

        COUNT(
            CASE
                WHEN index_type IN ('BITMAP', 'FUNCTION-BASED BITMAP')
                THEN 1
            END
        ) AS bitmap_indexes

    FROM application_indexes
)
SELECT
    'PRIMARY KEY CONSTRAINTS' AS category,
    pk_count AS total
FROM constraint_summary

UNION ALL

SELECT 'UNIQUE CONSTRAINTS', uk_count
FROM constraint_summary

UNION ALL

SELECT 'FOREIGN KEY CONSTRAINTS', fk_count
FROM constraint_summary

UNION ALL

SELECT 'FUNCTION-BASED APPLICATION INDEXES', function_indexes
FROM index_summary

UNION ALL

SELECT 'BITMAP APPLICATION INDEXES', bitmap_indexes
FROM index_summary

UNION ALL

SELECT 'APPLICATION / CONSTRAINT INDEXES', application_indexes
FROM index_summary

UNION ALL

SELECT 'ORACLE-MANAGED LOB INDEXES', COUNT(*)
FROM user_indexes
WHERE index_type = 'LOB'

UNION ALL

SELECT 'ALL USER_INDEXES ROWS', COUNT(*)
FROM user_indexes;

PROMPT
PROMPT ================================================================================
PROMPT FOREIGN KEY LEADING-COLUMN COVERAGE SUMMARY
PROMPT ================================================================================
PROMPT

WITH fk_column_lists AS
(
    SELECT
        c.table_name,
        c.constraint_name,
        COUNT(*) AS fk_column_count

    FROM user_constraints c

    JOIN user_cons_columns cc
      ON cc.constraint_name = c.constraint_name
     AND cc.table_name = c.table_name

    WHERE c.constraint_type = 'R'

    GROUP BY
        c.table_name,
        c.constraint_name
),
matched_indexes AS
(
    SELECT
        fk.table_name,
        fk.constraint_name,
        idx.index_name

    FROM fk_column_lists fk

    JOIN user_indexes idx
      ON idx.table_name = fk.table_name
     AND idx.index_type IN ('NORMAL', 'FUNCTION-BASED NORMAL')
     AND idx.status = 'VALID'
     AND idx.visibility = 'VISIBLE'
     AND idx.partitioned = 'NO'
     AND NVL(idx.funcidx_status, 'ENABLED') = 'ENABLED'

    JOIN user_ind_columns ic
      ON ic.index_name = idx.index_name
     AND ic.table_name = idx.table_name
     AND ic.column_position <= fk.fk_column_count

    JOIN user_cons_columns cc
      ON cc.table_name = fk.table_name
     AND cc.constraint_name = fk.constraint_name
     AND cc.column_name = ic.column_name

    GROUP BY
        fk.table_name,
        fk.constraint_name,
        fk.fk_column_count,
        idx.index_name

    HAVING COUNT(DISTINCT ic.column_name) = fk.fk_column_count
),
coverage AS
(
    SELECT
        fk.table_name,
        fk.constraint_name,

        CASE
            WHEN EXISTS
            (
                SELECT 1
                FROM matched_indexes mi
                WHERE mi.table_name = fk.table_name
                  AND mi.constraint_name = fk.constraint_name
            )
            THEN 1
            ELSE 0
        END AS covered

    FROM fk_column_lists fk
)
SELECT
    COUNT(*) AS foreign_key_count,

    COUNT(
        CASE WHEN covered = 1 THEN 1 END
    ) AS covered_foreign_keys,

    COUNT(
        CASE WHEN covered = 0 THEN 1 END
    ) AS uncovered_foreign_keys,

    ROUND(
        COUNT(CASE WHEN covered = 1 THEN 1 END) * 100
        / NULLIF(COUNT(*), 0),
        2
    ) AS coverage_percent

FROM coverage;

PROMPT
PROMPT ================================================================================
PROMPT FOREIGN KEY LEADING-COLUMN COVERAGE DETAILS
PROMPT ================================================================================
PROMPT

WITH fk_column_lists AS
(
    SELECT
        c.table_name,
        c.constraint_name,
        COUNT(*) AS fk_column_count,

        LISTAGG(cc.column_name, ', ')
            WITHIN GROUP (ORDER BY cc.position) AS fk_columns_display

    FROM user_constraints c

    JOIN user_cons_columns cc
      ON cc.constraint_name = c.constraint_name
     AND cc.table_name = c.table_name

    WHERE c.constraint_type = 'R'

    GROUP BY
        c.table_name,
        c.constraint_name
),
matched_indexes AS
(
    SELECT
        fk.table_name,
        fk.constraint_name,
        idx.index_name

    FROM fk_column_lists fk

    JOIN user_indexes idx
      ON idx.table_name = fk.table_name
     AND idx.index_type IN ('NORMAL', 'FUNCTION-BASED NORMAL')
     AND idx.status = 'VALID'
     AND idx.visibility = 'VISIBLE'
     AND idx.partitioned = 'NO'
     AND NVL(idx.funcidx_status, 'ENABLED') = 'ENABLED'

    JOIN user_ind_columns ic
      ON ic.index_name = idx.index_name
     AND ic.table_name = idx.table_name
     AND ic.column_position <= fk.fk_column_count

    JOIN user_cons_columns cc
      ON cc.table_name = fk.table_name
     AND cc.constraint_name = fk.constraint_name
     AND cc.column_name = ic.column_name

    GROUP BY
        fk.table_name,
        fk.constraint_name,
        fk.fk_column_count,
        idx.index_name

    HAVING COUNT(DISTINCT ic.column_name) = fk.fk_column_count
)
SELECT
    fk.table_name,
    fk.constraint_name,
    fk.fk_columns_display AS foreign_key_columns,

    MIN(mi.index_name) AS covering_index,

    CASE
        WHEN COUNT(mi.index_name) > 0
        THEN 'LEADING COLUMNS COVERED'
        ELSE 'NO LEADING INDEX'
    END AS coverage_status

FROM fk_column_lists fk

LEFT JOIN matched_indexes mi
  ON mi.table_name = fk.table_name
 AND mi.constraint_name = fk.constraint_name

GROUP BY
    fk.table_name,
    fk.constraint_name,
    fk.fk_columns_display

ORDER BY
    CASE
        WHEN COUNT(mi.index_name) = 0 THEN 1
        ELSE 0
    END,
    fk.table_name,
    fk.constraint_name;

PROMPT
PROMPT ================================================================================
PROMPT APPLICATION INDEX STRUCTURE
PROMPT ================================================================================
PROMPT

SELECT
    idx.table_name,
    idx.index_name,
    idx.index_type,
    idx.uniqueness,
    COUNT(ic.column_name) AS number_of_columns

FROM user_indexes idx

JOIN user_ind_columns ic
  ON ic.table_name = idx.table_name
 AND ic.index_name = idx.index_name

WHERE idx.index_type NOT IN ('LOB', 'IOT - TOP')

GROUP BY
    idx.table_name,
    idx.index_name,
    idx.index_type,
    idx.uniqueness

ORDER BY
    number_of_columns DESC,
    idx.table_name,
    idx.index_name;

PROMPT
PROMPT End of index coverage analysis.
