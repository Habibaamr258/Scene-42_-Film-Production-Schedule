-- ============================================================================
-- Scene 42 — Complete Cover Sheet Verification Script for SSMS
-- Open this file in SQL Server Management Studio (SSMS) and press F5 (Execute).
-- ============================================================================
USE Scene42;
GO
SET NOCOUNT ON;

-- ============================================================================
-- PART 1: CODE QUALITY — 21 Tables, PKs, FKs, UNIQUEs, CHECKs
-- ============================================================================
SELECT '1. CODE QUALITY SUMMARY' AS section,
       (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID('scene42')) AS total_tables,
       (SELECT COUNT(*) FROM sys.key_constraints WHERE type='PK' AND schema_id = SCHEMA_ID('scene42')) AS primary_keys,
       (SELECT COUNT(*) FROM sys.foreign_keys WHERE schema_id = SCHEMA_ID('scene42')) AS foreign_keys,
       (SELECT COUNT(*) FROM sys.key_constraints WHERE type='UQ' AND schema_id = SCHEMA_ID('scene42')) AS unique_constraints,
       (SELECT COUNT(*) FROM sys.check_constraints WHERE schema_id = SCHEMA_ID('scene42')) AS check_constraints;

SELECT t.name AS table_name, p.rows AS row_count
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
WHERE t.schema_id = SCHEMA_ID('scene42')
ORDER BY t.name;

-- ============================================================================
-- PART 2: FEATURES & COMPLETENESS — Awkward Cases in Live Data
-- ============================================================================
-- 2A. Actors playing 2+ characters (double roles)
SELECT '2A. Double-role Actors' AS check_case, a.full_name, COUNT(DISTINCT ca.character_id) AS roles_count,
       STRING_AGG(c.character_name, ', ') AS characters
FROM scene42.cast_assignment ca
JOIN scene42.actor a ON a.actor_id = ca.actor_id
JOIN scene42.character c ON c.character_id = ca.character_id
GROUP BY a.actor_id, a.full_name
HAVING COUNT(DISTINCT ca.character_id) >= 2;

-- 2B. Characters played by 2+ actors (young/old/double)
SELECT '2B. Multi-actor Characters' AS check_case, c.character_name, COUNT(DISTINCT ca.actor_id) AS actors_count,
       STRING_AGG(CONCAT(a.full_name, ' (', ca.version_label, ')'), ', ') AS cast_list
FROM scene42.cast_assignment ca
JOIN scene42.actor a ON a.actor_id = ca.actor_id
JOIN scene42.character c ON c.character_id = ca.character_id
GROUP BY c.character_id, c.character_name
HAVING COUNT(DISTINCT ca.actor_id) >= 2;

-- 2C. Scene shot across multiple days (part_no)
SELECT '2C. Multi-day Scene' AS check_case, s.scene_number, s.heading, ss.part_no,
       CONVERT(VARCHAR(10), d.shoot_date, 23) AS shoot_date, l.name AS location_name
FROM scene42.scene_schedule ss
JOIN scene42.scene s ON s.scene_id = ss.scene_id
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.location l ON l.location_id = ss.location_id
WHERE ss.scene_id IN (SELECT scene_id FROM scene42.scene_schedule GROUP BY scene_id HAVING COUNT(*) >= 2)
ORDER BY s.scene_number, ss.part_no;

-- ============================================================================
-- PART 3: CORRECT FUNCTIONALITY — Queries Q1 to Q9
-- ============================================================================
-- Q1: Scenes needing actors on 2026-12-10
SELECT 'Q1' AS query_id, s.scene_number, s.heading, ss.part_no, l.name AS location_name, a.full_name AS actor_name, c.character_name
FROM scene42.scene_schedule ss
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.scene s ON s.scene_id = ss.scene_id
JOIN scene42.location l ON l.location_id = ss.location_id
JOIN scene42.scene_character sc ON sc.scene_id = s.scene_id
JOIN scene42.cast_assignment ca ON ca.cast_assignment_id = sc.cast_assignment_id
JOIN scene42.actor a ON a.actor_id = ca.actor_id
JOIN scene42.character c ON c.character_id = ca.character_id
WHERE d.shoot_date = '2026-12-10'
ORDER BY s.scene_number, a.full_name;

-- Q2: Scheduled days where location permit is expired / invalid
SELECT 'Q2' AS query_id, CONVERT(VARCHAR(10), d.shoot_date, 23) AS shoot_date, s.scene_number, l.name AS location_name,
       'EXPIRED / NO VALID PERMIT' AS permit_status
FROM scene42.scene_schedule ss
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.scene s ON s.scene_id = ss.scene_id
JOIN scene42.location l ON l.location_id = ss.location_id
WHERE NOT EXISTS (
    SELECT 1 FROM scene42.permit p
    WHERE p.location_id = l.location_id AND d.shoot_date BETWEEN p.valid_from AND p.valid_to
)
ORDER BY d.shoot_date, s.scene_number;

-- Q3: Props & Costumes used across different shooting days (Continuity)
SELECT 'Q3' AS query_id, i.item_name, i.item_type, COUNT(DISTINCT ss.day_id) AS distinct_days,
       STRING_AGG(CONCAT('Sc ', s.scene_number, ' (', CONVERT(VARCHAR(10), d.shoot_date, 23), ': ', u.state_note, ')'), ' | ') AS continuity_trail
FROM scene42.item i
JOIN scene42.scene_item_use u ON u.item_id = i.item_id
JOIN scene42.scene s ON s.scene_id = u.scene_id
JOIN scene42.scene_schedule ss ON ss.scene_id = s.scene_id
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
GROUP BY i.item_id, i.item_name, i.item_type
HAVING COUNT(DISTINCT ss.day_id) >= 2
ORDER BY distinct_days DESC, i.item_name;

-- Q4: Scenes still shootable if Actor 1 is unavailable (Anti-Join)
SELECT 'Q4' AS query_id, s.scene_number, s.heading, s.setting_type, s.time_of_day
FROM scene42.scene s
WHERE NOT EXISTS (
    SELECT 1 FROM scene42.scene_character sc
    JOIN scene42.cast_assignment ca ON ca.cast_assignment_id = sc.cast_assignment_id
    WHERE sc.scene_id = s.scene_id AND ca.actor_id = 1
)
ORDER BY s.scene_number;

-- Q5: Scenes not yet scheduled on any shooting day
SELECT 'Q5' AS query_id, s.scene_id, s.scene_number, s.heading, s.setting_type, s.time_of_day
FROM scene42.scene s
WHERE NOT EXISTS (SELECT 1 FROM scene42.scene_schedule ss WHERE ss.scene_id = s.scene_id)
ORDER BY s.scene_number;

-- Q6: Crew double-booking check (same day)
SELECT 'Q6' AS query_id, CONVERT(VARCHAR(10), d.shoot_date, 23) AS shoot_date, cm.full_name AS crew_member, COUNT(*) AS assignments_same_day
FROM scene42.crew_assignment ca
JOIN scene42.scene_schedule ss ON ss.schedule_id = ca.schedule_id
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.crew_member cm ON cm.crew_member_id = ca.crew_member_id
GROUP BY d.shoot_date, cm.crew_member_id, cm.full_name
HAVING COUNT(*) > 1
ORDER BY d.shoot_date, cm.full_name;

-- Q7: Number of scenes per location and per shooting day
SELECT 'Q7' AS query_id, CONVERT(VARCHAR(10), d.shoot_date, 23) AS shoot_date, l.name AS location_name, COUNT(*) AS scene_count
FROM scene42.scene_schedule ss
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.location l ON l.location_id = ss.location_id
GROUP BY d.shoot_date, l.name
ORDER BY d.shoot_date, l.name;

-- Q8: Actors ranked by number of scheduled shooting days
SELECT 'Q8' AS query_id, a.full_name, COUNT(DISTINCT ss.day_id) AS scheduled_days, COUNT(DISTINCT ca.character_id) AS roles_count
FROM scene42.actor a
JOIN scene42.cast_assignment ca ON ca.actor_id = a.actor_id
JOIN scene42.scene_character sc ON sc.cast_assignment_id = ca.cast_assignment_id
JOIN scene42.scene_schedule ss ON ss.scene_id = sc.scene_id
GROUP BY a.actor_id, a.full_name
ORDER BY scheduled_days DESC, a.full_name;

-- Q9: Call Sheet for 2026-12-10
SELECT 'Q9' AS query_id, ss.shoot_order, s.scene_number, ss.part_no, s.heading, l.name AS location_name,
       CASE WHEN EXISTS (SELECT 1 FROM scene42.permit p WHERE p.location_id = l.location_id AND d.shoot_date BETWEEN p.valid_from AND p.valid_to)
            THEN 'VALID' ELSE 'NO VALID PERMIT' END AS permit_status
FROM scene42.scene_schedule ss
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.scene s ON s.scene_id = ss.scene_id
JOIN scene42.location l ON l.location_id = ss.location_id
WHERE d.shoot_date = '2026-12-10'
ORDER BY ss.shoot_order;

-- ============================================================================
-- PART 4: CONSTRAINT REJECTION TESTS (5 Invalid Inserts)
-- ============================================================================
DECLARE @results TABLE (test_id VARCHAR(10), rule_tested NVARCHAR(100), status VARCHAR(20), sql_error NVARCHAR(400));

BEGIN TRY
    INSERT INTO scene42.shooting_day (shoot_date) VALUES ('2026-12-10');
    INSERT INTO @results VALUES ('C1', 'Duplicate shooting date (UNIQUE)', 'UNEXPECTED OK', '');
END TRY
BEGIN CATCH
    INSERT INTO @results VALUES ('C1', 'Duplicate shooting date (UNIQUE)', 'REJECTED (PASS)', ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    INSERT INTO scene42.call_sheet (day_id, call_time, wrap_time) VALUES (12, '20:00', '06:00');
    INSERT INTO @results VALUES ('C2', 'Call time after wrap time (CHECK)', 'UNEXPECTED OK', '');
END TRY
BEGIN CATCH
    INSERT INTO @results VALUES ('C2', 'Call time after wrap time (CHECK)', 'REJECTED (PASS)', ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    INSERT INTO scene42.scene_schedule (scene_id, day_id, location_id, shoot_order, part_no) VALUES (999, 1, 1, 9, 1);
    INSERT INTO @results VALUES ('C3', 'Non-existent scene 999 (FOREIGN KEY)', 'UNEXPECTED OK', '');
END TRY
BEGIN CATCH
    INSERT INTO @results VALUES ('C3', 'Non-existent scene 999 (FOREIGN KEY)', 'REJECTED (PASS)', ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    INSERT INTO scene42.permit (location_id, issuing_authority, valid_from, valid_to) VALUES (1, 'Demo', '2026-12-31', '2026-12-01');
    INSERT INTO @results VALUES ('C4', 'Permit ends before start (CHECK)', 'UNEXPECTED OK', '');
END TRY
BEGIN CATCH
    INSERT INTO @results VALUES ('C4', 'Permit ends before start (CHECK)', 'REJECTED (PASS)', ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    INSERT INTO scene42.equipment_booking (equipment_id, schedule_id) VALUES (1, 4);
    INSERT INTO @results VALUES ('C5', 'Double equipment booking (UNIQUE)', 'UNEXPECTED OK', '');
END TRY
BEGIN CATCH
    INSERT INTO @results VALUES ('C5', 'Double equipment booking (UNIQUE)', 'REJECTED (PASS)', ERROR_MESSAGE());
END CATCH;

SELECT * FROM @results;
GO
