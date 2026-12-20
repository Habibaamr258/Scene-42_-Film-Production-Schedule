
-- Scene 42 - Member 2
-- Business Rules Validation Tests

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @script1 INT;
DECLARE @script2 INT;
DECLARE @scene_id INT;
DECLARE @character1 INT;
DECLARE @character2 INT;
DECLARE @actor_id INT;
DECLARE @cast_id INT;
DECLARE @violations INT;
DECLARE @passed INT = 0;
DECLARE @failed INT = 0;

-- Prepare two different scripts
INSERT INTO scene42.script (title, version_label)
VALUES (N'Business Test Film A', N'TEST');

SET @script1 = SCOPE_IDENTITY();

INSERT INTO scene42.script (title, version_label)
VALUES (N'Business Test Film B', N'TEST');

SET @script2 = SCOPE_IDENTITY();

-- Character without a cast assignment
INSERT INTO scene42.character
    (script_id, character_name)
VALUES (@script1, N'Uncast Character');

SET @character1 = SCOPE_IDENTITY();

-- Character belonging to another script
INSERT INTO scene42.character
    (script_id, character_name)
VALUES (@script2, N'Foreign Character');

SET @character2 = SCOPE_IDENTITY();

INSERT INTO scene42.actor (full_name)
VALUES (N'Test Actor');

SET @actor_id = SCOPE_IDENTITY();

INSERT INTO scene42.cast_assignment
    (character_id, actor_id, version_label)
VALUES (@character2, @actor_id, 'MAIN');

SET @cast_id = SCOPE_IDENTITY();

INSERT INTO scene42.scene
    (script_id, scene_number, heading,
     setting_type, time_of_day,
     estimated_length_minutes)
VALUES
    (@script1, '42', N'Business Test Scene',
     'INT', 'DAY', 5);

SET @scene_id = SCOPE_IDENTITY();

-- T16: Detect a character without casting
PRINT 'T16 - Uncast character validation';

SELECT c.character_id, c.character_name
FROM scene42.character AS c
WHERE c.character_id = @character1
AND NOT EXISTS (
    SELECT 1
    FROM scene42.cast_assignment AS ca
    WHERE ca.character_id = c.character_id
);

SET @violations = @@ROWCOUNT;

IF @violations = 1
BEGIN
    PRINT 'T16 PASS: Uncast character detected';
    SET @passed += 1;
END
ELSE
BEGIN
    PRINT 'T16 FAIL';
    SET @failed += 1;
END;

-- Introduce cross-script inconsistency
INSERT INTO scene42.scene_character
    (scene_id, cast_assignment_id, is_speaking)
VALUES (@scene_id, @cast_id, 1);

-- T17: Detect cross-script assignment
PRINT 'T17 - Script consistency validation';

SELECT
    s.scene_number,
    s.script_id AS scene_script,
    c.character_name,
    c.script_id AS character_script
FROM scene42.scene_character AS sc
JOIN scene42.scene AS s
    ON sc.scene_id = s.scene_id
JOIN scene42.cast_assignment AS ca
    ON sc.cast_assignment_id =
       ca.cast_assignment_id
JOIN scene42.character AS c
    ON ca.character_id = c.character_id
WHERE s.scene_id = @scene_id
AND s.script_id <> c.script_id;

SET @violations = @@ROWCOUNT;

IF @violations = 1
BEGIN
    PRINT 'T17 PASS: Script mismatch detected';
    SET @passed += 1;
END
ELSE
BEGIN
    PRINT 'T17 FAIL';
    SET @failed += 1;
END;

ROLLBACK TRANSACTION;

SELECT
    @passed AS passed_tests,
    @failed AS failed_tests,
    @passed + @failed AS total_tests;

PRINT 'Business rule test data rolled back.';

IF @failed > 0
    THROW 50003, 'Business rule tests failed.', 1;
