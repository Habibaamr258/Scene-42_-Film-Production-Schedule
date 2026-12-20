
-- Scene 42 - Member 2
-- Negative Constraint Tests

SET NOCOUNT ON;
SET XACT_ABORT OFF;

BEGIN TRANSACTION;

DECLARE @script_id INT;
DECLARE @passed INT = 0;
DECLARE @failed INT = 0;

-- Valid test fixture
INSERT INTO scene42.script (title, version_label)
VALUES (N'Constraint Test Film', N'TEST');

SET @script_id = SCOPE_IDENTITY();

INSERT INTO scene42.scene
    (script_id, scene_number, heading,
     setting_type, time_of_day,
     estimated_length_minutes)
VALUES
    (@script_id, '1', N'Test Scene',
     'INT', 'DAY', 5);


-- T01: Invalid Foreign Key
BEGIN TRY
    INSERT INTO scene42.scene
        (script_id, scene_number, heading,
         setting_type, time_of_day,
         estimated_length_minutes)
    VALUES
        (-1, '2', N'Invalid Script',
         'INT', 'DAY', 5);

    PRINT 'T01 FAIL: Invalid foreign key accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%fk_scene_script%'
    BEGIN
        PRINT 'T01 PASS: Invalid foreign key rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T01 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T02: Negative scene duration
BEGIN TRY
    INSERT INTO scene42.scene
        (script_id, scene_number, heading,
         setting_type, time_of_day,
         estimated_length_minutes)
    VALUES
        (@script_id, '3', N'Invalid Duration',
         'INT', 'DAY', -5);

    PRINT 'T02 FAIL: Negative duration accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%ck_scene_length%'
    BEGIN
        PRINT 'T02 PASS: Negative duration rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T02 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T03: Invalid setting type
BEGIN TRY
    INSERT INTO scene42.scene
        (script_id, scene_number, heading,
         setting_type, time_of_day,
         estimated_length_minutes)
    VALUES
        (@script_id, '4', N'Invalid Setting',
         'UNKNOWN', 'DAY', 5);

    PRINT 'T03 FAIL: Invalid setting accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%ck_scene_setting%'
    BEGIN
        PRINT 'T03 PASS: Invalid setting rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T03 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T04: Duplicate script version
BEGIN TRY
    INSERT INTO scene42.script
        (title, version_label)
    VALUES
        (N'Constraint Test Film', N'TEST');

    PRINT 'T04 FAIL: Duplicate script accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2601, 2627)
       AND ERROR_MESSAGE()
           LIKE '%uq_script_title_version%'
    BEGIN
        PRINT 'T04 PASS: Duplicate script rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T04 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T05: Duplicate scene number
BEGIN TRY
    INSERT INTO scene42.scene
        (script_id, scene_number, heading,
         setting_type, time_of_day,
         estimated_length_minutes)
    VALUES
        (@script_id, '1', N'Duplicate Scene',
         'EXT', 'NIGHT', 3);

    PRINT 'T05 FAIL: Duplicate scene accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2601, 2627)
       AND ERROR_MESSAGE()
           LIKE '%uq_scene_script_number%'
    BEGIN
        PRINT 'T05 PASS: Duplicate scene rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T05 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- Remove test data
ROLLBACK TRANSACTION;

-- Test summary
SELECT
    @passed AS passed_tests,
    @failed AS failed_tests,
    @passed + @failed AS total_tests;

PRINT 'Test data rolled back.';

IF @failed > 0
    THROW 50001, 'Constraint tests failed.', 1;
