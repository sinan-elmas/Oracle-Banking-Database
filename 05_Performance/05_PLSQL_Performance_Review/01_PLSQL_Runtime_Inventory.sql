
-- ============================================================================
-- Script Name : 01_PLSQL_Runtime_Inventory.sql
-- Module      : 05_Performance / 05_PLSQL_Performance_Review
-- Project     : Oracle Banking Database
-- Database    : Oracle AI Database 26ai Enterprise Edition
-- Version     : 23.26.1.0.0
-- Schema      : BANKING_DB
-- Tool        : Oracle SQL Developer
-- ============================================================================
--
-- Purpose
--   Establishes a read-only PL/SQL object inventory before SQL activity
--   analysis and performance assessment.
--
--   The report includes:
--     * Package specification and body inventory
--     * Compilation status and PL/SQL compiler settings
--     * Public subprogram and argument counts
--     * Source-code size indicators
--     * Trigger configuration and compilation status
--     * Direct package dependencies
--     * Inventory validation against project-specific expected values
--
-- Usage
--   Execute as the BANKING_DB schema owner.
--   Run the complete script or individual report sections.
--
-- Important Notes
--   * The inventory scope is limited to packages, package bodies, and triggers.
--     Standalone procedures and functions are not included.
--   * Source line and byte counts describe stored source code rather than
--     executed instructions, compiled code size, or runtime performance.
--   * SOURCE_KB values are calculated using 1024 bytes per unit (KiB).
--   * Missing source metrics are displayed as zero.
--   * Public subprogram counts describe exposed APIs, not runtime frequency.
--   * Overloaded subprograms are counted separately.
--   * Function return values are excluded from argument counts.
--   * IN/OUT arguments contribute to both input and output argument counts.
--   * ENABLED trigger status does not independently establish VALID
--     compilation status.
--   * Package specification and body dependencies are grouped by package name.
--   * Dependency counts represent metadata records, not runtime access counts.
--   * Dependency analysis covers selected direct dependency types only.
--     Indirect dependencies and all dynamic SQL references are not captured.
--   * Compilation error counts represent ERROR messages, not invalid objects.
--   * Disabled compiler warnings do not establish the absence of potential
--     warning conditions in the source code.
--   * Compiler setting checks in the inventory summary cover packages and
--     package bodies only. Missing settings are reviewed in the detailed
--     package compilation report.
--   * Expected inventory values represent the project-specific baseline
--     and should be reviewed when the schema structure changes.
--   * REVIEW flags identify metadata conditions that require inspection.
--   * NO FLAG and PASS results do not establish efficient runtime performance.
--   * Performance conclusions require representative runtime evidence.
--
-- Safety
--   Read-only. No DDL, DML, recompilation, statistics collection, application
--   procedure execution, or database object modification.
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
PROMPT === 01. PL/SQL Runtime Inventory - Report Scope ===
PROMPT

SELECT
    USER AS schema_name,
    COUNT(DISTINCT CASE
        WHEN object_type = 'PACKAGE'
        THEN object_name
    END) AS package_count,
    COUNT(DISTINCT CASE
        WHEN object_type = 'PACKAGE BODY'
        THEN object_name
    END) AS package_body_count,
    COUNT(DISTINCT CASE
        WHEN object_type = 'TRIGGER'
        THEN object_name
    END) AS trigger_count,
    TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS') AS report_time
FROM user_objects
WHERE object_type IN (
    'PACKAGE',
    'PACKAGE BODY',
    'TRIGGER'
);


PROMPT
PROMPT === 02. Package Compilation and Compiler Settings ===
PROMPT

WITH package_objects AS
(
    SELECT
        object_name,
        object_type,
        status,
        last_ddl_time
    FROM user_objects
    WHERE object_type IN (
        'PACKAGE',
        'PACKAGE BODY'
    )
),
source_metrics AS
(
    SELECT
        name AS object_name,
        type AS object_type,
        COUNT(*) AS source_lines,
        SUM(LENGTHB(text)) AS source_bytes
    FROM user_source
    WHERE type IN (
        'PACKAGE',
        'PACKAGE BODY'
    )
    GROUP BY
        name,
        type
),
public_api AS
(
    SELECT
        object_name,
        COUNT(*) AS public_subprograms
    FROM user_procedures
    WHERE object_type = 'PACKAGE'
      AND procedure_name IS NOT NULL
    GROUP BY
        object_name
)
SELECT
    obj.object_name,
    obj.object_type,
    obj.status,

    settings.plsql_code_type,
    settings.plsql_optimize_level,
    settings.plsql_debug,
    settings.plsql_warnings,

    CASE
        WHEN obj.object_type = 'PACKAGE'
        THEN NVL(api.public_subprograms, 0)
        ELSE NULL
    END AS public_subprograms,

    NVL(src.source_lines, 0) AS source_lines,

    ROUND(
        NVL(src.source_bytes, 0) / 1024,
        2
    ) AS source_kb,

    TO_CHAR(
        obj.last_ddl_time,
        'DD-MON-YYYY HH24:MI:SS'
    ) AS last_ddl_time,

    CASE
        WHEN obj.status <> 'VALID'
            THEN 'INVALID'
        WHEN settings.plsql_optimize_level IS NULL
            THEN 'SETTINGS REVIEW'
        WHEN settings.plsql_optimize_level < 2
            THEN 'OPTIMIZE REVIEW'
        WHEN settings.plsql_debug = 'TRUE'
            THEN 'DEBUG ENABLED'
        ELSE
            'NO FLAG'
    END AS review_flag

FROM package_objects obj

LEFT JOIN user_plsql_object_settings settings
       ON settings.name = obj.object_name
      AND settings.type = obj.object_type

LEFT JOIN source_metrics src
       ON src.object_name = obj.object_name
      AND src.object_type = obj.object_type

LEFT JOIN public_api api
       ON api.object_name = obj.object_name

ORDER BY
    obj.object_name,
    CASE obj.object_type
        WHEN 'PACKAGE' THEN 1
        WHEN 'PACKAGE BODY' THEN 2
        ELSE 3
    END;


PROMPT
PROMPT === 03. Package API Inventory ===
PROMPT

WITH argument_summary AS
(
    SELECT
        object_id,
        subprogram_id,

        COUNT(*) AS argument_count,

        SUM(
            CASE
                WHEN in_out IN ('IN', 'IN/OUT')
                THEN 1
                ELSE 0
            END
        ) AS in_arguments,

        SUM(
            CASE
                WHEN in_out IN ('OUT', 'IN/OUT')
                THEN 1
                ELSE 0
            END
        ) AS out_arguments

    FROM user_arguments
    WHERE package_name IS NOT NULL
      AND data_level = 0
      AND position > 0

    GROUP BY
        object_id,
        subprogram_id
)
SELECT
    proc.object_name AS package_name,
    proc.procedure_name AS subprogram_name,
    'SUBPROGRAM' AS subprogram_type,
    NVL(proc.overload, '-') AS overload,
    NVL(args.argument_count, 0) AS argument_count,
    NVL(args.in_arguments, 0) AS in_arguments,
    NVL(args.out_arguments, 0) AS out_arguments

FROM user_procedures proc

LEFT JOIN argument_summary args
       ON args.object_id = proc.object_id
      AND args.subprogram_id = proc.subprogram_id

WHERE proc.object_type = 'PACKAGE'
  AND proc.procedure_name IS NOT NULL

ORDER BY
    proc.object_name,
    proc.subprogram_id,
    proc.procedure_name;


PROMPT
PROMPT === 04. Trigger Inventory ===
PROMPT

WITH trigger_source AS
(
    SELECT
        name AS trigger_name,
        COUNT(*) AS source_lines,
        SUM(LENGTHB(text)) AS source_bytes
    FROM user_source
    WHERE type = 'TRIGGER'
    GROUP BY
        name
)
SELECT
    trg.trigger_name,
    trg.trigger_type,
    trg.triggering_event,
    trg.table_owner,
    trg.table_name,
    trg.base_object_type,
    trg.action_type,
    trg.status AS trigger_status,
    obj.status AS compilation_status,

    NVL(src.source_lines, 0) AS source_lines,

    ROUND(
        NVL(src.source_bytes, 0) / 1024,
        2
    ) AS source_kb

FROM user_triggers trg

LEFT JOIN user_objects obj
       ON obj.object_name = trg.trigger_name
      AND obj.object_type = 'TRIGGER'

LEFT JOIN trigger_source src
       ON src.trigger_name = trg.trigger_name

ORDER BY
    trg.trigger_name;


PROMPT
PROMPT === 05. Direct Package Dependency Inventory ===
PROMPT

SELECT
    name AS package_name,
    referenced_owner,
    referenced_name,
    referenced_type,
    COUNT(*) AS dependency_count
FROM user_dependencies
WHERE type IN (
    'PACKAGE',
    'PACKAGE BODY'
)
  AND referenced_type IN (
    'TABLE',
    'VIEW',
    'SEQUENCE',
    'PACKAGE',
    'SYNONYM',
    'TYPE'
)
GROUP BY
    name,
    referenced_owner,
    referenced_name,
    referenced_type
ORDER BY
    name,
    referenced_type,
    referenced_owner,
    referenced_name;


PROMPT
PROMPT === 06. PL/SQL Inventory Summary ===
PROMPT

WITH metrics AS
(
    SELECT
        'PACKAGE_SPECIFICATIONS' AS metric_name,
        COUNT(*) AS metric_value,
        9 AS expected_value
    FROM user_objects
    WHERE object_type = 'PACKAGE'

    UNION ALL

    SELECT
        'PACKAGE_BODIES',
        COUNT(*),
        9
    FROM user_objects
    WHERE object_type = 'PACKAGE BODY'

    UNION ALL

    SELECT
        'VALID_PACKAGE_SPECIFICATIONS',
        COUNT(*),
        9
    FROM user_objects
    WHERE object_type = 'PACKAGE'
      AND status = 'VALID'

    UNION ALL

    SELECT
        'VALID_PACKAGE_BODIES',
        COUNT(*),
        9
    FROM user_objects
    WHERE object_type = 'PACKAGE BODY'
      AND status = 'VALID'

    UNION ALL

    SELECT
        'TRIGGERS',
        COUNT(*),
        7
    FROM user_triggers

    UNION ALL

    SELECT
        'ENABLED_TRIGGERS',
        COUNT(*),
        7
    FROM user_triggers
    WHERE status = 'ENABLED'

    UNION ALL

    SELECT
        'VALID_TRIGGERS',
        COUNT(*),
        7
    FROM user_objects
    WHERE object_type = 'TRIGGER'
      AND status = 'VALID'

    UNION ALL

    SELECT
        'PLSQL_COMPILATION_ERRORS',
        COUNT(*),
        0
    FROM user_errors
    WHERE type IN (
        'PACKAGE',
        'PACKAGE BODY',
        'TRIGGER'
    )
      AND attribute = 'ERROR'

    UNION ALL

    SELECT
        'LOW_OPTIMIZATION_LEVEL_OBJECTS',
        COUNT(*),
        0
    FROM user_plsql_object_settings
    WHERE type IN (
        'PACKAGE',
        'PACKAGE BODY'
    )
      AND plsql_optimize_level < 2

    UNION ALL

    SELECT
        'DEBUG_ENABLED_OBJECTS',
        COUNT(*),
        0
    FROM user_plsql_object_settings
    WHERE type IN (
        'PACKAGE',
        'PACKAGE BODY'
    )
      AND plsql_debug = 'TRUE'
)
SELECT
    metric_name,
    metric_value,
    expected_value,

    CASE
        WHEN metric_value = expected_value
            THEN 'PASS'
        ELSE
            'REVIEW'
    END AS metric_status

FROM metrics

ORDER BY
    CASE metric_name
        WHEN 'PACKAGE_SPECIFICATIONS' THEN 1
        WHEN 'PACKAGE_BODIES' THEN 2
        WHEN 'VALID_PACKAGE_SPECIFICATIONS' THEN 3
        WHEN 'VALID_PACKAGE_BODIES' THEN 4
        WHEN 'TRIGGERS' THEN 5
        WHEN 'ENABLED_TRIGGERS' THEN 6
        WHEN 'VALID_TRIGGERS' THEN 7
        WHEN 'PLSQL_COMPILATION_ERRORS' THEN 8
        WHEN 'LOW_OPTIMIZATION_LEVEL_OBJECTS' THEN 9
        WHEN 'DEBUG_ENABLED_OBJECTS' THEN 10
        ELSE 99
    END;


PROMPT
PROMPT End of PL/SQL Runtime Inventory Report
PROMPT
