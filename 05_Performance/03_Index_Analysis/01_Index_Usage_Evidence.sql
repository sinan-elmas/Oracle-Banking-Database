
-- ============================================================================
-- Script Name : 01_Index_Usage_Evidence.sql
-- Module      : 05_Performance / 03_Index_Analysis
-- Project     : Oracle Banking Database
-- Database    : Oracle AI Database 26ai Enterprise Edition
-- Version     : 23.26.1.0.0
-- Schema      : BANKING_DB
-- Tool        : Oracle SQL Developer
--
-- Purpose
--   Collects index reference evidence from SQL execution plans currently
--   available in the shared pool.
--
--   The analysis consists of three sections:
--     1. Index Usage Evidence Summary
--     2. Index Usage Evidence Details
--     3. Observed Index Access Operations
--
-- Usage
--   1. Connect as BANKING_DB.
--   2. Execute each query individually.
--   3. Review the overall index observation summary.
--   4. Examine index properties and constraint relationships.
--   5. Evaluate observed index access operations.
--
-- Important Notes
--   * LOB and IOT - TOP indexes are excluded from the analysis scope.
--   * OBSERVED IN SHARED POOL indicates that an index is referenced
--     by at least one currently cached execution plan.
--   * NOT OBSERVED does not prove that an index is unused.
--   * Cached plan references do not prove actual operation execution.
--   * PLAN_OCCURRENCES and OCCURRENCE_COUNT represent plan records,
--     not actual index execution counts.
--   * DISTINCT_SQL_COUNT represents the number of distinct SQL IDs.
--   * LAST_OBSERVED is derived from associated cursor activity and
--     does not establish the exact last usage time of an index.
--   * CONSTRAINT_ROLE and index UNIQUENESS are separate properties.
--   * Shared pool contents may change due to cursor aging, flushing,
--     instance restart, or workload activity.
--   * Results represent the shared pool contents at collection time.
--   * Index removal decisions require representative workload
--     observations and additional supporting evidence.
--   * Constraint-supporting indexes must not be classified as
--     removable solely from shared pool observations.
--   * Access to V$SQL and V$SQL_PLAN is required.
--
-- Safety: Read-only.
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
PROMPT INDEX USAGE EVIDENCE SUMMARY
PROMPT ================================================================================
PROMPT

WITH current_indexes AS
(
    SELECT
        index_name
    FROM user_indexes
    WHERE index_type NOT IN
          (
              'LOB',
              'IOT - TOP'
          )
),
observed_indexes AS
(
    SELECT DISTINCT
        plan.object_name AS index_name
    FROM v$sql_plan plan
    JOIN current_indexes idx
      ON idx.index_name = plan.object_name
    WHERE plan.object_owner = USER
      AND plan.operation LIKE 'INDEX%'
      AND plan.object_name IS NOT NULL
)
SELECT
    USER AS schema_name,

    COUNT(*) AS total_indexes,

    COUNT(
        CASE
            WHEN observed.index_name IS NOT NULL THEN 1
        END
    ) AS observed_indexes,

    COUNT(
        CASE
            WHEN observed.index_name IS NULL THEN 1
        END
    ) AS not_observed_indexes,

    ROUND(
        COUNT(
            CASE
                WHEN observed.index_name IS NOT NULL THEN 1
            END
        ) * 100
        / NULLIF(COUNT(*), 0),
        2
    ) AS observation_percent,

    TO_CHAR(
        SYSDATE,
        'DD-MON-YYYY HH24:MI:SS'
    ) AS report_time

FROM current_indexes idx

LEFT JOIN observed_indexes observed
       ON observed.index_name = idx.index_name;

PROMPT
PROMPT ================================================================================
PROMPT INDEX USAGE EVIDENCE DETAILS
PROMPT ================================================================================
PROMPT

WITH constraint_indexes AS
(
    SELECT
        index_name,

        MAX(
            CASE constraint_type
                WHEN 'P' THEN 'PRIMARY KEY'
                WHEN 'U' THEN 'UNIQUE'
            END
        ) AS constraint_role

    FROM user_constraints

    WHERE constraint_type IN ('P', 'U')
      AND index_name IS NOT NULL

    GROUP BY
        index_name
),
plan_usage AS
(
    SELECT
        plan.object_name AS index_name,

        COUNT(*) AS plan_occurrences,

        COUNT(
            DISTINCT plan.sql_id
        ) AS distinct_sql_count,

        MAX(
            sql_data.last_active_time
        ) AS last_observed

    FROM v$sql_plan plan

    LEFT JOIN v$sql sql_data
           ON sql_data.sql_id = plan.sql_id
          AND sql_data.child_number = plan.child_number

    WHERE plan.object_owner = USER
      AND plan.operation LIKE 'INDEX%'
      AND plan.object_name IS NOT NULL

    GROUP BY
        plan.object_name
)
SELECT
    idx.table_name,
    idx.index_name,
    idx.index_type,

    NVL(
        constraint_info.constraint_role,
        'NON-CONSTRAINT'
    ) AS constraint_role,

    idx.uniqueness,
    idx.visibility,
    idx.status,

    NVL(
        usage_info.plan_occurrences,
        0
    ) AS plan_occurrences,

    NVL(
        usage_info.distinct_sql_count,
        0
    ) AS distinct_sql_count,

    TO_CHAR(
        usage_info.last_observed,
        'DD-MON-YYYY HH24:MI:SS'
    ) AS last_observed,

    CASE
        WHEN usage_info.index_name IS NOT NULL
            THEN 'OBSERVED IN SHARED POOL'
        ELSE 'NOT OBSERVED'
    END AS observation_status

FROM user_indexes idx

LEFT JOIN constraint_indexes constraint_info
       ON constraint_info.index_name = idx.index_name

LEFT JOIN plan_usage usage_info
       ON usage_info.index_name = idx.index_name

WHERE idx.index_type NOT IN
      (
          'LOB',
          'IOT - TOP'
      )

ORDER BY
    CASE
        WHEN usage_info.index_name IS NULL THEN 1
        ELSE 0
    END,
    NVL(
        usage_info.distinct_sql_count,
        0
    ) DESC,
    idx.table_name,
    idx.index_name;

PROMPT
PROMPT ================================================================================
PROMPT OBSERVED INDEX ACCESS OPERATIONS
PROMPT ================================================================================
PROMPT

SELECT
    plan.object_name AS index_name,

    plan.operation
    ||
    CASE
        WHEN plan.options IS NOT NULL
            THEN ' ' || plan.options
        ELSE ''
    END AS access_operation,

    COUNT(*) AS occurrence_count,

    COUNT(
        DISTINCT plan.sql_id
    ) AS distinct_sql_count

FROM v$sql_plan plan

JOIN user_indexes idx
  ON idx.index_name = plan.object_name

WHERE plan.object_owner = USER
  AND plan.operation LIKE 'INDEX%'
  AND idx.index_type NOT IN
      (
          'LOB',
          'IOT - TOP'
      )

GROUP BY
    plan.object_name,
    plan.operation,
    plan.options

ORDER BY
    plan.object_name,
    occurrence_count DESC,
    access_operation;

PROMPT
PROMPT End of index usage evidence report.
