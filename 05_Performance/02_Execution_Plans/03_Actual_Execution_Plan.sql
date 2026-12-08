-- ============================================================================
-- Script Name : 03_Actual_Execution_Plan.sql
-- Module      : 05_Performance / 02_Execution_Plans
-- Project     : Oracle Banking Database
-- Database    : Oracle AI Database 26ai Enterprise Edition
-- Version     : 23.26.1.0.0
-- Schema      : BANKING_DB
-- Tool        : Oracle SQL Developer
--
-- Purpose
--   Displays the actual cursor execution plan and runtime statistics
--   using DBMS_XPLAN.DISPLAY_CURSOR.
--   This reusable script supports all 15 SQL report performance analyses.
--
-- Usage
--   1. Execute the target SQL report with GATHER_PLAN_STATISTICS.
--   2. Fetch all result rows.
--   3. Obtain the SQL ID and child number from
--      02_SQL_Execution_Metrics.sql.
--   4. Enter these values in the query below.
--
-- Important Notes
--   * ALLSTATS LAST displays available last-execution runtime statistics.
--   * The target cursor must be available in the shared pool.
--   * Access to the required dynamic performance views is necessary.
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
PROMPT ACTUAL EXECUTION PLAN
PROMPT ================================================================================
PROMPT

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY_CURSOR(
        '&sql_id',
        &child_number,
        'ALLSTATS LAST +PREDICATE +ALIAS'
    )
);

PROMPT
PROMPT End of actual execution plan report.