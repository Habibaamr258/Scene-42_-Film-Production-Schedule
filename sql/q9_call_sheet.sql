-- ==========================================
-- Q9: Complete call sheet for one shooting day (Member 6)
-- Change @shoot_date to print another day (valid dates: 2026-12-10 .. 2026-12-24).
-- 2026-12-10 is the fullest day: scenes 1-3 at Cairo Tower and Studio Misr.
-- ==========================================
SET NOCOUNT ON;
DECLARE @shoot_date DATE = '20261210';
DECLARE @day_id INT = (SELECT day_id FROM scene42.shooting_day WHERE shoot_date = @shoot_date);
IF @day_id IS NULL
    THROW 50901, N'Q9: there is no shooting day for this date.', 1;

PRINT 'Q9.1 - Day header (call / wrap)';
SELECT d.shoot_date,
       CONVERT(VARCHAR(5), cs.call_time, 108) AS call_time,
       CONVERT(VARCHAR(5), cs.wrap_time, 108) AS wrap_time
FROM scene42.shooting_day AS d
LEFT JOIN scene42.call_sheet AS cs ON cs.day_id = d.day_id
WHERE d.day_id = @day_id;

PRINT 'Q9.2 - Scenes in shooting order, with location and permit status';
SELECT ss.shoot_order, s.scene_number, ss.part_no, s.heading,
       s.setting_type, s.time_of_day, l.name AS location_name,
       CASE WHEN EXISTS (SELECT 1 FROM scene42.permit AS p
                         WHERE p.location_id = l.location_id
                           AND @shoot_date BETWEEN p.valid_from AND p.valid_to)
            THEN 'VALID' ELSE 'NO VALID PERMIT' END AS permit_status
FROM scene42.scene_schedule AS ss
JOIN scene42.scene    AS s ON s.scene_id    = ss.scene_id
JOIN scene42.location AS l ON l.location_id = ss.location_id
WHERE ss.day_id = @day_id
ORDER BY ss.shoot_order;

PRINT 'Q9.3 - Cast needed (with availability check)';
SELECT ss.shoot_order, s.scene_number, c.character_name, ca.version_label,
       a.full_name AS actor_name, sc.is_speaking,
       CASE WHEN EXISTS (SELECT 1 FROM scene42.actor_availability AS av
                         WHERE av.actor_id = a.actor_id
                           AND @shoot_date BETWEEN av.unavailable_from AND av.unavailable_to)
            THEN 'UNAVAILABLE' ELSE 'OK' END AS actor_availability
FROM scene42.scene_schedule AS ss
JOIN scene42.scene           AS s  ON s.scene_id = ss.scene_id
JOIN scene42.scene_character AS sc ON sc.scene_id = ss.scene_id
JOIN scene42.cast_assignment AS ca ON ca.cast_assignment_id = sc.cast_assignment_id
JOIN scene42.character       AS c  ON c.character_id = ca.character_id
JOIN scene42.actor           AS a  ON a.actor_id = ca.actor_id
WHERE ss.day_id = @day_id
ORDER BY ss.shoot_order, c.character_name;

PRINT 'Q9.4 - Crew (with availability check)';
SELECT ss.shoot_order, s.scene_number, cm.full_name AS crew_member, cr.role_name,
       CASE WHEN EXISTS (SELECT 1 FROM scene42.crew_availability AS cv
                         WHERE cv.crew_member_id = cm.crew_member_id
                           AND @shoot_date BETWEEN cv.unavailable_from AND cv.unavailable_to)
            THEN 'UNAVAILABLE' ELSE 'OK' END AS crew_availability
FROM scene42.scene_schedule  AS ss
JOIN scene42.scene           AS s  ON s.scene_id = ss.scene_id
JOIN scene42.crew_assignment AS cas ON cas.schedule_id = ss.schedule_id
JOIN scene42.crew_member     AS cm ON cm.crew_member_id = cas.crew_member_id
JOIN scene42.crew_role       AS cr ON cr.crew_role_id = cas.crew_role_id
WHERE ss.day_id = @day_id
ORDER BY ss.shoot_order, cr.role_name, cm.full_name;

PRINT 'Q9.5 - Equipment and vehicles';
SELECT ss.shoot_order, s.scene_number, e.asset_tag, e.equipment_name, e.equipment_category
FROM scene42.scene_schedule    AS ss
JOIN scene42.scene             AS s  ON s.scene_id = ss.scene_id
JOIN scene42.equipment_booking AS eb ON eb.schedule_id = ss.schedule_id
JOIN scene42.equipment         AS e  ON e.equipment_id = eb.equipment_id
WHERE ss.day_id = @day_id
ORDER BY ss.shoot_order, e.equipment_category, e.asset_tag;

PRINT 'Q9.6 - Props and costumes (continuity state)';
SELECT ss.shoot_order, s.scene_number, i.item_name, i.item_type, u.state_note
FROM scene42.scene_schedule  AS ss
JOIN scene42.scene           AS s ON s.scene_id = ss.scene_id
JOIN scene42.scene_item_use  AS u ON u.scene_id = ss.scene_id
JOIN scene42.item            AS i ON i.item_id = u.item_id
WHERE ss.day_id = @day_id
ORDER BY ss.shoot_order, i.item_type, i.item_name;
