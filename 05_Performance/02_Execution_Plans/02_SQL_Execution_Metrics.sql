-- ============================================================================
-- Script Name : 02_SQL_Execution_Metrics.sql
-- Module      : 05_Performance / 02_Execution_Plans
-- Project     : Oracle Banking Database
-- Database    : Oracle AI Database 26ai Enterprise Edition
-- Version     : 23.26.1.0.0
-- Schema      : BANKING_DB
-- Tool        : Oracle SQL Developer
--
-- Purpose
--   Identifies SQL cursors and retrieves performance metrics from V$SQL.
--   This reusable script supports all 15 SQL report performance analyses.
--
-- Usage
--   1. Execute the target SQL report with GATHER_PLAN_STATISTICS.
--   2. Fetch all result rows.
--   3. Identify the SQL ID and child number using the first query.
--   4. Enter these values in the second query.
--   5. Verify fetch completion using END_OF_FETCH_COUNT.
--   6. Use metric deltas when isolating a single execution from
--      cumulative cursor statistics.
--
-- Important Notes
--   * SQL_FULLTEXT is used to search the complete SQL statement.
--   * V$SQL metrics are cumulative for each child cursor.
--   * END_OF_FETCH_COUNT identifies fully completed executions.
--   * FETCHES represents the number of fetch calls.
--   * Incomplete fetches may produce misleading performance measurements.
--   * Delta analysis requires before and after measurements of the
--     same child cursor without intervening executions.
--   * Elapsed time and CPU time are converted from microseconds to seconds.
--   * Cursors may disappear from the shared pool.
--   * Access to V$SQL is required.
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
PROMPT SQL CURSOR IDENTIFICATION
PROMPT ================================================================================
PROMPT

SELECT
    s.sql_id,
    s.child_number,
    s.plan_hash_value,
    s.parsing_schema_name,
    s.executions,
    s.end_of_fetch_count,

    TO_CHAR(
        s.last_active_time,
        'DD-MON-YYYY HH24:MI:SS'
    ) AS last_active_time,

    SUBSTR(s.sql_text, 1, 100) AS sql_text

FROM v$sql s

WHERE s.parsing_schema_name = USER
  AND UPPER(s.sql_fulltext) LIKE '%GATHER_PLAN_STATISTICS%'
  AND UPPER(s.sql_fulltext) NOT LIKE '%V$SQL%'

ORDER BY
    s.last_active_time DESC,
    s.sql_id,
    s.child_number;

PROMPT
PROMPT ================================================================================
PROMPT SQL EXECUTION METRICS
PROMPT ================================================================================
PROMPT

SELECT
    sql_id,
    child_number,
    plan_hash_value,
    executions,
    end_of_fetch_count,
    fetches,
    rows_processed,
    buffer_gets,
    disk_reads,

    ROUND(
        elapsed_time / 1000000,
        6
    ) AS elapsed_seconds,

    ROUND(
        cpu_time / 1000000,
        6
    ) AS cpu_seconds

FROM v$sql

WHERE sql_id = '&sql_id'
  AND child_number = &child_number
  AND parsing_schema_name = USER;

PROMPT
PROMPT End of SQL execution metrics report.