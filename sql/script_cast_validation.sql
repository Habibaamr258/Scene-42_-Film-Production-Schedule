-- Scene 42 | Member 2 | Business-rule validation (read only)
SET NOCOUNT ON;
PRINT 'V1 - Characters without cast assignments (expected: zero rows)';
SELECT c.character_id, c.script_id, c.character_name
FROM scene42.character AS c
WHERE NOT EXISTS (SELECT 1 FROM scene42.cast_assignment AS ca WHERE ca.character_id = c.character_id)
ORDER BY c.character_id;
PRINT 'V2 - Cross-script casting mismatches (expected: zero rows)';
SELECT s.scene_id, s.script_id AS scene_script_id, c.character_id,
       c.script_id AS character_script_id, sc.cast_assignment_id
FROM scene42.scene_character AS sc
JOIN scene42.scene AS s ON s.scene_id = sc.scene_id
JOIN scene42.cast_assignment AS ca ON ca.cast_assignment_id = sc.cast_assignment_id
JOIN scene42.character AS c ON c.character_id = ca.character_id
WHERE s.script_id <> c.script_id
ORDER BY s.scene_id, sc.cast_assignment_id;
IF EXISTS (SELECT 1 FROM scene42.character AS c WHERE NOT EXISTS (SELECT 1 FROM scene42.cast_assignment AS ca WHERE ca.character_id = c.character_id))
 OR EXISTS (SELECT 1 FROM scene42.scene_character AS sc JOIN scene42.scene AS s ON s.scene_id=sc.scene_id JOIN scene42.cast_assignment AS ca ON ca.cast_assignment_id=sc.cast_assignment_id JOIN scene42.character AS c ON c.character_id=ca.character_id WHERE s.script_id<>c.script_id)
    THROW 50002, 'Member 2 business-rule validation failed.', 1;
PRINT 'PASS - Both Member 2 business-rule checks returned zero violations.';
