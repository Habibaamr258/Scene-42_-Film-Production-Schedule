-- Scene 42 - Member 2
-- Failure recovery and rollback tests.
-- Run against the updated integrated test dataset.

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'Scene42_M2_BuildTest'
    THROW 51300, 'Incorrect test database.', 1;

IF @@TRANCOUNT <> 0
    THROW 51301, 'Unexpected active transaction.', 1;

SELECT
    SYSDATETIME() AS run_at,
    DB_NAME() AS database_name,
    SERVERPROPERTY('ProductVersion') AS engine_version;

-- Capture baseline row counts.

DECLARE @scripts INT = (SELECT COUNT(*) FROM scene42.script);
DECLARE @scenes INT = (SELECT COUNT(*) FROM scene42.scene);
DECLARE @characters INT = (SELECT COUNT(*) FROM scene42.character);
DECLARE @actors INT = (SELECT COUNT(*) FROM scene42.actor);
DECLARE @casts INT = (SELECT COUNT(*) FROM scene42.cast_assignment);
DECLARE @appearances INT = (SELECT COUNT(*) FROM scene42.scene_character);

-- T26: Invalid time_of_day must be rejected.

DECLARE @time_rejected BIT = 0;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO scene42.scene (
        script_id,
        scene_number,
        heading,
        setting_type,
        time_of_day,
        estimated_length_minutes
    )
    VALUES (
        1, 'T26', N'Test Scene',
        'INT', 'MIDNIGHT', 5
    );

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%ck_scene_time%'
        SET @time_rejected = 1;
    ELSE
        THROW;
END CATCH;

IF @time_rejected <> 1
    THROW 51326, 'T26 FAIL: Invalid time accepted.', 1;

PRINT 'T26 PASS: Invalid time_of_day rejected.';

-- T27: Failure during a transaction must
-- roll back previously inserted rows.

DECLARE @failure_detected BIT = 0;
DECLARE @probe_script INT;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO scene42.script (title, version_label)
    VALUES (N'Atomicity Test', N'TEST');

    SET @probe_script = SCOPE_IDENTITY();

    -- Deliberately violate the script foreign key.

    INSERT INTO scene42.scene (
        script_id,
        scene_number,
        heading,
        setting_type,
        time_of_day,
        estimated_length_minutes
    )
    VALUES (
        -1, 'T27', N'Invalid FK Test',
        'INT', 'DAY', 5
    );

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%fk_scene_script%'
        SET @failure_detected = 1;
    ELSE
        THROW;
END CATCH;

IF @failure_detected <> 1
    THROW 51327, 'T27 FAIL: Expected FK error missing.', 1;

IF EXISTS (
    SELECT 1
    FROM scene42.script
    WHERE script_id = @probe_script
)
    THROW 51328, 'T27 FAIL: Partial data survived.', 1;

PRINT 'T27 PASS: Failed transaction restored data.';

-- T28: Verify baseline counts and transaction state.

IF (SELECT COUNT(*) FROM scene42.script) <> @scripts
OR (SELECT COUNT(*) FROM scene42.scene) <> @scenes
OR (SELECT COUNT(*) FROM scene42.character) <> @characters
OR (SELECT COUNT(*) FROM scene42.actor) <> @actors
OR (SELECT COUNT(*) FROM scene42.cast_assignment) <> @casts
OR (SELECT COUNT(*) FROM scene42.scene_character) <> @appearances
OR @@TRANCOUNT <> 0
    THROW 51329, 'T28 FAIL: Baseline not restored.', 1;

PRINT 'T28 PASS: Baseline row counts restored.';

SELECT
    3 AS passed_tests,
    0 AS failed_tests,
    3 AS total_tests;

PRINT 'ALL RECOVERY TESTS PASSED.';