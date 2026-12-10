-- Scene 42 - Member 2
-- Safe and isolated database build test.
-- Run using SQLCMD from the repository root.
-- Target database: Scene42_M2_BuildTest.

:on error exit

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'Scene42_M2_BuildTest'
    THROW 51024, 'Unsafe database. Build test aborted.', 1;

IF @@TRANCOUNT <> 0
    THROW 51025, 'An active transaction already exists.', 1;

IF SCHEMA_ID(N'scene42') IS NULL
    THROW 51026, 'Required schema does not exist.', 1;

IF EXISTS (
    SELECT 1
    FROM sys.tables
    WHERE schema_id = SCHEMA_ID(N'scene42')
      AND name NOT IN (
          'script', 'scene', 'character',
          'actor', 'cast_assignment', 'scene_character'
      )
)
    THROW 51027, 'Unexpected project tables detected.', 1;

SELECT
    SYSDATETIME() AS run_at,
    DB_NAME() AS database_name,
    SERVERPROPERTY('ProductVersion') AS engine_version;

SELECT name
INTO #baseline_tables
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'scene42');

BEGIN TRANSACTION;

DROP TABLE IF EXISTS scene42.scene_character;
DROP TABLE IF EXISTS scene42.cast_assignment;
DROP TABLE IF EXISTS scene42.actor;
DROP TABLE IF EXISTS scene42.character;
DROP TABLE IF EXISTS scene42.scene;
DROP TABLE IF EXISTS scene42.script;

GO

:r sql\02_script_cast.sql

GO

IF (
    SELECT COUNT(*)
    FROM sys.tables
    WHERE schema_id = SCHEMA_ID(N'scene42')
) <> 6
    THROW 51028, 'Build failed: expected six tables.', 1;

IF (
    SELECT COUNT(*)
    FROM sys.foreign_keys
    WHERE schema_id = SCHEMA_ID(N'scene42')
) <> 6
    THROW 51029, 'Build failed: expected six foreign keys.', 1;

ROLLBACK TRANSACTION;

IF EXISTS (
    SELECT name FROM #baseline_tables
    EXCEPT
    SELECT name FROM sys.tables
    WHERE schema_id = SCHEMA_ID(N'scene42')
)
OR EXISTS (
    SELECT name FROM sys.tables
    WHERE schema_id = SCHEMA_ID(N'scene42')
    EXCEPT
    SELECT name FROM #baseline_tables
)
    THROW 51030, 'Rollback verification failed.', 1;

DROP TABLE #baseline_tables;

PRINT 'PASS: All six Member 2 tables created.';
PRINT 'PASS: All six foreign keys created.';
PRINT 'PASS: Original table set restored.';
PRINT 'PASS: Isolated build test completed.';

GO