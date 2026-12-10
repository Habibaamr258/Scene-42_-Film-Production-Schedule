
-- Scene 42 - Member 2
-- Character and Casting Constraint Tests
-- Tests T06 through T15

SET NOCOUNT ON;
SET XACT_ABORT OFF;

BEGIN TRANSACTION;

DECLARE @script_id INT;
DECLARE @scene_id INT;
DECLARE @char1 INT;
DECLARE @char2 INT;
DECLARE @actor1 INT;
DECLARE @actor2 INT;
DECLARE @cast1 INT;
DECLARE @passed INT = 0;
DECLARE @failed INT = 0;

-- ==========================================
-- Prepare test data
-- ==========================================

INSERT INTO scene42.script (title, version_label)
VALUES (N'Cast Constraint Test', N'TEST');

SET @script_id = SCOPE_IDENTITY();

INSERT INTO scene42.character
    (script_id, character_name)
VALUES (@script_id, N'Adam');

SET @char1 = SCOPE_IDENTITY();

INSERT INTO scene42.character
    (script_id, character_name)
VALUES (@script_id, N'Youssef');

SET @char2 = SCOPE_IDENTITY();

INSERT INTO scene42.actor (full_name)
VALUES (N'Omar');

SET @actor1 = SCOPE_IDENTITY();

INSERT INTO scene42.actor (full_name)
VALUES (N'Ahmed');

SET @actor2 = SCOPE_IDENTITY();

INSERT INTO scene42.cast_assignment
    (character_id, actor_id, version_label)
VALUES (@char1, @actor1, 'YOUNG');

SET @cast1 = SCOPE_IDENTITY();

INSERT INTO scene42.scene
    (script_id, scene_number, heading,
     setting_type, time_of_day,
     estimated_length_minutes)
VALUES
    (@script_id, '1', N'Test Scene',
     'INT', 'DAY', 5);

SET @scene_id = SCOPE_IDENTITY();

INSERT INTO scene42.scene_character
    (scene_id, cast_assignment_id, is_speaking)
VALUES (@scene_id, @cast1, 1);


-- ==========================================
-- Positive tests
-- ==========================================

-- T06: One actor plays multiple characters
BEGIN TRY
    INSERT INTO scene42.cast_assignment
        (character_id, actor_id, version_label)
    VALUES (@char2, @actor1, 'MAIN');

    PRINT 'T06 PASS: Actor can play multiple characters';
    SET @passed += 1;
END TRY
BEGIN CATCH
    PRINT 'T06 FAIL: ' + ERROR_MESSAGE();
    SET @failed += 1;
END CATCH;


-- T07: One character has multiple actors
BEGIN TRY
    INSERT INTO scene42.cast_assignment
        (character_id, actor_id, version_label)
    VALUES (@char1, @actor2, 'OLD');

    PRINT 'T07 PASS: Character can have multiple actors';
    SET @passed += 1;
END TRY
BEGIN CATCH
    PRINT 'T07 FAIL: ' + ERROR_MESSAGE();
    SET @failed += 1;
END CATCH;


-- T08: Different actors may share a name
BEGIN TRY
    INSERT INTO scene42.actor (full_name)
    VALUES (N'Omar');

    PRINT 'T08 PASS: Duplicate actor name allowed';
    SET @passed += 1;
END TRY
BEGIN CATCH
    PRINT 'T08 FAIL: ' + ERROR_MESSAGE();
    SET @failed += 1;
END CATCH;


-- ==========================================
-- Negative tests
-- ==========================================

-- T09: Duplicate character within a script
BEGIN TRY
    INSERT INTO scene42.character
        (script_id, character_name)
    VALUES (@script_id, N'Adam');

    PRINT 'T09 FAIL: Duplicate character accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2601, 2627)
       AND ERROR_MESSAGE()
           LIKE '%uq_character_script_name%'
    BEGIN
        PRINT 'T09 PASS: Duplicate character rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T09 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T10: Duplicate cast assignment
BEGIN TRY
    INSERT INTO scene42.cast_assignment
        (character_id, actor_id, version_label)
    VALUES (@char1, @actor1, 'YOUNG');

    PRINT 'T10 FAIL: Duplicate casting accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2601, 2627)
       AND ERROR_MESSAGE()
           LIKE '%uq_cast_character_actor_version%'
    BEGIN
        PRINT 'T10 PASS: Duplicate casting rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T10 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T11: Invalid casting version
BEGIN TRY
    INSERT INTO scene42.cast_assignment
        (character_id, actor_id, version_label)
    VALUES (@char1, @actor1, 'INVALID');

    PRINT 'T11 FAIL: Invalid version accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%ck_cast_version%'
    BEGIN
        PRINT 'T11 PASS: Invalid version rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T11 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T12: Nonexistent actor
BEGIN TRY
    INSERT INTO scene42.cast_assignment
        (character_id, actor_id, version_label)
    VALUES (@char1, -1, 'MAIN');

    PRINT 'T12 FAIL: Invalid actor accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%fk_cast_actor%'
    BEGIN
        PRINT 'T12 PASS: Invalid actor rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T12 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T13: Nonexistent cast assignment
BEGIN TRY
    INSERT INTO scene42.scene_character
        (scene_id, cast_assignment_id, is_speaking)
    VALUES (@scene_id, -1, 1);

    PRINT 'T13 FAIL: Invalid casting accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%fk_sc_cast%'
    BEGIN
        PRINT 'T13 PASS: Invalid casting rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T13 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T14: Duplicate scene-casting relationship
BEGIN TRY
    INSERT INTO scene42.scene_character
        (scene_id, cast_assignment_id, is_speaking)
    VALUES (@scene_id, @cast1, 0);

    PRINT 'T14 FAIL: Duplicate appearance accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() IN (2601, 2627)
       AND ERROR_MESSAGE() LIKE '%pk_scene_character%'
    BEGIN
        PRINT 'T14 PASS: Duplicate appearance rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T14 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- T15: Nonexistent character
BEGIN TRY
    INSERT INTO scene42.cast_assignment
        (character_id, actor_id, version_label)
    VALUES (-1, @actor1, 'MAIN');

    PRINT 'T15 FAIL: Invalid character accepted';
    SET @failed += 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
       AND ERROR_MESSAGE() LIKE '%fk_cast_character%'
    BEGIN
        PRINT 'T15 PASS: Invalid character rejected';
        SET @passed += 1;
    END
    ELSE
    BEGIN
        PRINT 'T15 FAIL: ' + ERROR_MESSAGE();
        SET @failed += 1;
    END
END CATCH;


-- ==========================================
-- Cleanup and results
-- ==========================================

ROLLBACK TRANSACTION;

SELECT
    @passed AS passed_tests,
    @failed AS failed_tests,
    @passed + @failed AS total_tests;

PRINT 'Test data rolled back.';

IF @failed > 0
    THROW 50002, 'Casting constraint tests failed.', 1;
