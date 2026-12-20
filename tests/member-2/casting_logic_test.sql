
-- Scene 42 - Member 2
-- Test 01: Casting relationship correctness

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @script_id INT;
DECLARE @character_id INT;
DECLARE @omar_id INT;
DECLARE @ahmed_id INT;
DECLARE @young_cast_id INT;
DECLARE @old_cast_id INT;
DECLARE @scene42_id INT;
DECLARE @scene43_id INT;

-- Create test script
INSERT INTO scene42.script (title, version_label)
VALUES (N'Casting Test Film', N'TEST');

SET @script_id = SCOPE_IDENTITY();

-- Create character
INSERT INTO scene42.character
    (script_id, character_name)
VALUES
    (@script_id, N'Adam');

SET @character_id = SCOPE_IDENTITY();

-- Create two actors
INSERT INTO scene42.actor (full_name)
VALUES (N'Omar');

SET @omar_id = SCOPE_IDENTITY();

INSERT INTO scene42.actor (full_name)
VALUES (N'Ahmed');

SET @ahmed_id = SCOPE_IDENTITY();

-- Assign both actors to the same character
INSERT INTO scene42.cast_assignment
    (character_id, actor_id, version_label)
VALUES
    (@character_id, @omar_id, 'YOUNG');

SET @young_cast_id = SCOPE_IDENTITY();

INSERT INTO scene42.cast_assignment
    (character_id, actor_id, version_label)
VALUES
    (@character_id, @ahmed_id, 'OLD');

SET @old_cast_id = SCOPE_IDENTITY();

-- Create two scenes
INSERT INTO scene42.scene
    (script_id, scene_number, heading,
     setting_type, time_of_day,
     estimated_length_minutes)
VALUES
    (@script_id, '42', N'Young Adam',
     'INT', 'DAY', 3);

SET @scene42_id = SCOPE_IDENTITY();

INSERT INTO scene42.scene
    (script_id, scene_number, heading,
     setting_type, time_of_day,
     estimated_length_minutes)
VALUES
    (@script_id, '43', N'Old Adam',
     'EXT', 'NIGHT', 4);

SET @scene43_id = SCOPE_IDENTITY();

-- Assign the correct actor to each scene
INSERT INTO scene42.scene_character
    (scene_id, cast_assignment_id, is_speaking)
VALUES
    (@scene42_id, @young_cast_id, 1),
    (@scene43_id, @old_cast_id, 1);

-- Retrieve scene cast
SELECT
    s.scene_number,
    ch.character_name,
    a.full_name AS actor_name,
    ca.version_label,
    sc.is_speaking
FROM scene42.scene AS s
JOIN scene42.scene_character AS sc
    ON s.scene_id = sc.scene_id
JOIN scene42.cast_assignment AS ca
    ON sc.cast_assignment_id = ca.cast_assignment_id
JOIN scene42.character AS ch
    ON ca.character_id = ch.character_id
JOIN scene42.actor AS a
    ON ca.actor_id = a.actor_id
WHERE s.script_id = @script_id
ORDER BY s.scene_number;

PRINT 'OLD DESIGN - Incorrect casting path';

SELECT
    s.scene_number,
    ch.character_name,
    a.full_name AS actor_name,
    all_casts.version_label
FROM scene42.scene AS s
JOIN scene42.scene_character AS sc
    ON s.scene_id = sc.scene_id
JOIN scene42.cast_assignment AS selected_cast
    ON sc.cast_assignment_id =
       selected_cast.cast_assignment_id
JOIN scene42.character AS ch
    ON selected_cast.character_id =
       ch.character_id
JOIN scene42.cast_assignment AS all_casts
    ON ch.character_id = all_casts.character_id
JOIN scene42.actor AS a
    ON all_casts.actor_id = a.actor_id
WHERE s.script_id = @script_id
ORDER BY s.scene_number, a.full_name;

ROLLBACK TRANSACTION;

PRINT 'Casting test completed and rolled back.';
