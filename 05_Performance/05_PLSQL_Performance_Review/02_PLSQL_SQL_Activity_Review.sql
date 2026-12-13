
-- ============================================================================
-- Script Name : 02_PLSQL_SQL_Activity_Review.sql
-- Module      : 05_Performance / 05_PLSQL_Performance_Review
-- Project     : Oracle Banking Database
-- Database    : Oracle AI Database 26ai Enterprise Edition
-- Version     : 23.26.1.0.0
-- Schema      : BANKING_DB
-- Tool        : Oracle SQL Developer
--
-- Purpose
--   Reviews SQL activity currently retained in the shared SQL area and
--   associated with package bodies and triggers in the connected schema.
--
-- Usage
--   Connect as BANKING_DB and run the script using Run Script (F5).
--
-- Data Sources
--   * USER_OBJECTS
--   * V$SQL
--
-- Required Privilege
--   SELECT on V_$SQL (or equivalent access to V$SQL).
--
-- Important Notes
--   * Package bodies and triggers are discovered dynamically.
--   * V$SQL is a current shared-pool snapshot, not a permanent history.
--   * Each captured child cursor contains cumulative SQL statistics.
--   * Program association does not provide complete PL/SQL profiling.
--   * Missing cursor records do not prove that an object has never executed.
--   * Results may change between individual queries.
--
-- Safety
--   Read-only. No DDL, DML, cursor flush, statistics collection, or
--   application package execution is performed.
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
PROMPT ============================================================================
PROMPT 1. PL/SQL SQL ACTIVITY REVIEW - CAPTURE SCOPE
PROMPT ============================================================================
PROMPT

SELECT
    USER AS schema_name,
    TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS') AS report_time
FROM dual;


PROMPT
PROMPT ============================================================================
PROMPT 2. SHARED SQL AREA COVERAGE SUMMARY
PROMPT ============================================================================
PROMPT

WITH project_objects AS
(
    SELECT
        object_id,
        object_name,
        object_type
    FROM user_objects
    WHERE object_type IN (
        'PACKAGE BODY',
        'TRIGGER'
    )
),
captured_sql AS
(
    SELECT
        obj.object_id,
        sqlarea.sql_id,
        sqlarea.child_number
    FROM project_objects obj
    JOIN v$sql sqlarea
      ON sqlarea.program_id = obj.object_id
    WHERE sqlarea.parsing_schema_name = USER
),
project_totals AS
(
    SELECT COUNT(*) AS project_runtime_objects
    FROM project_objects
),
capture_totals AS
(
    SELECT
        COUNT(DISTINCT object_id) AS captured_runtime_objects,
        COUNT(DISTINCT sql_id) AS distinct_sql_ids,
        COUNT(*) AS child_cursors
    FROM captured_sql
)
SELECT
    p.project_runtime_objects,
    c.captured_runtime_objects,
    c.distinct_sql_ids,
    c.child_cursors
FROM project_totals p
CROSS JOIN capture_totals c;


PROMPT
PROMPT ============================================================================
PROMPT 3. ACTIVITY AGGREGATED BY PL/SQL OBJECT
PROMPT ============================================================================
PROMPT

WITH project_objects AS
(
    SELECT
        object_id,
        object_name,
        object_type
    FROM user_objects
    WHERE object_type IN (
        'PACKAGE BODY',
        'TRIGGER'
    )
),
object_activity AS
(
    SELECT
        obj.object_name,
        obj.object_type,

        COUNT(sqlarea.sql_id) AS child_cursors,
        COUNT(DISTINCT sqlarea.sql_id) AS distinct_sql_ids,

        NVL(SUM(sqlarea.executions), 0) AS executions,
        NVL(SUM(sqlarea.buffer_gets), 0) AS buffer_gets,
        NVL(SUM(sqlarea.disk_reads), 0) AS disk_reads,

        NVL(SUM(sqlarea.elapsed_time), 0) / 1000000
            AS elapsed_seconds,

        NVL(SUM(sqlarea.cpu_time), 0) / 1000000
            AS cpu_seconds,

        NVL(SUM(sqlarea.user_io_wait_time), 0) / 1000000
            AS user_io_seconds,

        NVL(SUM(sqlarea.application_wait_time), 0) / 1000000
            AS application_seconds,

        NVL(SUM(sqlarea.concurrency_wait_time), 0) / 1000000
            AS concurrency_seconds

    FROM project_objects obj

    LEFT JOIN v$sql sqlarea
           ON sqlarea.program_id = obj.object_id
          AND sqlarea.parsing_schema_name = USER

    GROUP BY
        obj.object_id,
        obj.object_name,
        obj.object_type
)
SELECT
    object_activity.*,

    CASE
        WHEN child_cursors = 0
            THEN 'NOT CAPTURED'
        WHEN executions = 0
            THEN 'NO EXECUTIONS'
        ELSE
            'CAPTURED'
    END AS capture_status

FROM object_activity

ORDER BY
    elapsed_seconds DESC,
    buffer_gets DESC,
    object_name;


PROMPT
PROMPT ============================================================================
PROMPT 4. TOP CAPTURED SQL STATEMENTS BY RESOURCE CONSUMPTION
PROMPT ============================================================================
PROMPT

-- Returns up to 25 captured child cursors.
-- Default ranking: total elapsed time.
-- For logical I/O analysis, swap the first two ORDER BY columns
-- and rerun the query to rank all matching cursors by buffer gets.

WITH project_objects AS
(
    SELECT
        object_id,
        object_name,
        object_type
    FROM user_objects
    WHERE object_type IN (
        'PACKAGE BODY',
        'TRIGGER'
    )
),
statement_activity AS
(
    SELECT
        obj.object_name,
        obj.object_type,
        sqlarea.sql_id,
        sqlarea.child_number,
        sqlarea.plan_hash_value,
        sqlarea.program_line#,
        sqlarea.executions,
        sqlarea.rows_processed,
        sqlarea.buffer_gets,
        sqlarea.disk_reads,

        sqlarea.elapsed_time / 1000000 AS elapsed_seconds,
        sqlarea.cpu_time / 1000000 AS cpu_seconds,
        sqlarea.plsql_exec_time / 1000000 AS plsql_seconds,

        CASE
            WHEN sqlarea.executions > 0
            THEN sqlarea.elapsed_time / sqlarea.executions / 1000
        END AS elapsed_ms_per_exec,

        CASE
            WHEN sqlarea.executions > 0
            THEN sqlarea.buffer_gets / sqlarea.executions
        END AS buffer_gets_per_exec,

        CASE
            WHEN sqlarea.executions > 0
            THEN sqlarea.disk_reads / sqlarea.executions
        END AS disk_reads_per_exec,

        CASE
            WHEN sqlarea.executions > 0
            THEN sqlarea.rows_processed / sqlarea.executions
        END AS rows_per_exec,

        TO_CHAR(
            sqlarea.last_active_time,
            'DD-MON-YYYY HH24:MI:SS'
        ) AS last_active_time,

        REGEXP_REPLACE(
            sqlarea.sql_text,
            '[[:space:]]+',
            ' '
        ) AS sql_text_preview

    FROM project_objects obj

    JOIN v$sql sqlarea
      ON sqlarea.program_id = obj.object_id

    WHERE sqlarea.parsing_schema_name = USER
)
SELECT *
FROM statement_activity
ORDER BY
    elapsed_seconds DESC,
    buffer_gets DESC,
    sql_id,
    child_number
FETCH FIRST 25 ROWS ONLY;


PROMPT
PROMPT ============================================================================
PROMPT 5. CAPTURED STATEMENTS WITH LOADS OR INVALIDATIONS
PROMPT ============================================================================
PROMPT

-- Review criteria:
--   LOADS > 1          : More than one recorded load.
--   INVALIDATIONS > 0  : At least one recorded invalidation.
-- These conditions identify review candidates, not confirmed problems.

WITH project_objects AS
(
    SELECT
        object_id,
        object_name,
        object_type
    FROM user_objects
    WHERE object_type IN (
        'PACKAGE BODY',
        'TRIGGER'
    )
)
SELECT
    obj.object_name,
    obj.object_type,
    sqlarea.sql_id,
    sqlarea.child_number,
    sqlarea.program_line#,
    sqlarea.executions,
    sqlarea.parse_calls,
    sqlarea.loads,
    sqlarea.invalidations,

    TO_CHAR(
        sqlarea.last_active_time,
        'DD-MON-YYYY HH24:MI:SS'
    ) AS last_active_time,

    REGEXP_REPLACE(
        sqlarea.sql_text,
        '[[:space:]]+',
        ' '
    ) AS sql_text_preview

FROM project_objects obj

JOIN v$sql sqlarea
  ON sqlarea.program_id = obj.object_id

WHERE sqlarea.parsing_schema_name = USER
  AND (
      sqlarea.loads > 1
      OR sqlarea.invalidations > 0
  )

ORDER BY
    sqlarea.invalidations DESC,
    sqlarea.loads DESC,
    obj.object_name,
    sqlarea.sql_id,
    sqlarea.child_number;


PROMPT
PROMPT ============================================================================
PROMPT INTERPRETATION NOTES
PROMPT ============================================================================
PROMPT
PROMPT CAPTURE SCOPE
PROMPT   V$SQL is a current shared-pool snapshot, not a permanent history.
PROMPT   Metrics are cumulative for each captured child cursor.
PROMPT   Distinct SQL IDs and child cursor counts may differ.
PROMPT   Results may change as cursors enter or leave the shared pool.
PROMPT
PROMPT CAPTURE STATUS
PROMPT   NOT CAPTURED  : No matching child cursor is currently available.
PROMPT   NO EXECUTIONS : Matching cursors exist but executions total zero.
PROMPT   CAPTURED      : Matching cursors exist with recorded executions.
PROMPT   Missing activity does not prove that an object has never executed.
PROMPT   Zero values for uncaptured objects represent missing captured activity.
PROMPT
PROMPT RESOURCE CONSUMPTION
PROMPT   SQL execution counts are not PL/SQL subprogram call counts.
PROMPT   Object-level SQL totals are not end-to-end PL/SQL execution times.
PROMPT   PLSQL_SECONDS does not represent the total runtime of a package.
PROMPT   Per-execution values are NULL when EXECUTIONS equals zero.
PROMPT   High total consumption may reflect high execution frequency.
PROMPT   High per-execution consumption requires plan and workload review.
PROMPT   Reported wait classes are not a complete elapsed time breakdown.
PROMPT
PROMPT SQL IDENTIFICATION
PROMPT   PROGRAM_LINE# can assist in locating associated PL/SQL source code.
PROMPT   SQL_TEXT_PREVIEW may be truncated and contains normalized whitespace.
PROMPT   Use V$SQL.SQL_FULLTEXT when the complete SQL text is required.
PROMPT
PROMPT CURSOR LOADS AND INVALIDATIONS
PROMPT   PARSE_CALLS does not represent the number of hard parses.
PROMPT   LOADS includes initial loads and reloads.
PROMPT   Loads and invalidations require DDL and shared-pool context.
PROMPT   An empty result does not establish the absence of historical issues.
PROMPT
PROMPT ============================================================================
PROMPT END OF PL/SQL SQL ACTIVITY REVIEW
PROMPT ============================================================================
