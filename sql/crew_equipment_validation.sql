-- Scene 42 - Member 4. Read-only; SQL Server 2022.
SET NOCOUNT ON;
SELECT SYSDATETIME() AS run_at, DB_NAME() AS database_name, SERVERPROPERTY('ProductVersion') AS engine_version;

-- Draft fixtures deliberately contain violations; nonzero findings are expected.
PRINT 'V-ACT - Scheduled actor absences';
-- V-ACT: scene parts scheduled on a date inside any persisted unavailable period of a required actor.
-- DISTINCT collapses overlapping periods and multiple cast_assignment rows. Reported, not blocked.
SELECT DISTINCT a.actor_id, a.full_name, ss.schedule_id, s.scene_number, d.shoot_date
FROM scene42.actor_availability AS av
JOIN scene42.actor             AS a  ON a.actor_id = av.actor_id
JOIN scene42.cast_assignment   AS ca ON ca.actor_id = av.actor_id
JOIN scene42.scene_character   AS sc ON sc.cast_assignment_id = ca.cast_assignment_id
JOIN scene42.scene_schedule    AS ss ON ss.scene_id = sc.scene_id
JOIN scene42.shooting_day      AS d  ON d.day_id = ss.day_id
JOIN scene42.scene             AS s  ON s.scene_id = ss.scene_id
WHERE d.shoot_date BETWEEN av.unavailable_from AND av.unavailable_to
ORDER BY a.actor_id, d.shoot_date, ss.schedule_id;

PRINT 'V-CREW - Scheduled crew absences';
-- V-CREW: crew members attached to a scene part on a date inside any persisted unavailable period.
SELECT DISTINCT cm.crew_member_id, cm.full_name, ss.schedule_id, s.scene_number, d.shoot_date
FROM scene42.crew_availability AS av
JOIN scene42.crew_member       AS cm  ON cm.crew_member_id = av.crew_member_id
JOIN scene42.crew_assignment   AS cas ON cas.crew_member_id = av.crew_member_id
JOIN scene42.scene_schedule    AS ss  ON ss.schedule_id = cas.schedule_id
JOIN scene42.shooting_day      AS d   ON d.day_id = ss.day_id
JOIN scene42.scene             AS s   ON s.scene_id = ss.scene_id
WHERE d.shoot_date BETWEEN av.unavailable_from AND av.unavailable_to
ORDER BY cm.crew_member_id, d.shoot_date, ss.schedule_id;

PRINT 'V-BR07 - Literal daily equipment policy (approval pending)';
-- V-BR07: equipment-days where one item serves more than one distinct SCENE (literal BR-07).
-- Meaning depends on the AR-2 decision: violations under BR-07-L, informational under BR-07-R.
SELECT e.equipment_id, e.asset_tag, d.shoot_date,
       COUNT(DISTINCT ss.scene_id) AS distinct_scenes
FROM scene42.equipment_booking AS eb
JOIN scene42.equipment      AS e  ON e.equipment_id = eb.equipment_id
JOIN scene42.scene_schedule AS ss ON ss.schedule_id = eb.schedule_id
JOIN scene42.shooting_day   AS d  ON d.day_id = ss.day_id
GROUP BY e.equipment_id, e.asset_tag, d.shoot_date
HAVING COUNT(DISTINCT ss.scene_id) > 1
ORDER BY e.equipment_id, d.shoot_date;
