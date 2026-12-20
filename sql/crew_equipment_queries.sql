-- Scene 42 - Member 4. Read-only; SQL Server 2022.
SET NOCOUNT ON;
SELECT SYSDATETIME() AS run_at, DB_NAME() AS database_name, SERVERPROPERTY('ProductVersion') AS engine_version;

-- Q4: Which scenes can still be shot if actor A is unavailable from @window_from to @window_to?
-- Scope: actor availability ONLY (not permits, crew, equipment or other actors).
-- Hypothetical: the window is a parameter; no availability rows are read.
-- A scene "requires" the actor if ANY cast_assignment of that actor (MAIN, YOUNG, OLD or DOUBLE)
-- appears in scene_character for the scene. Scene-level casting applies to every scheduled part.
SET NOCOUNT ON;
PRINT 'Q4 - Hypothetical actor absence';
DECLARE @actor_id    INT  = 1;
DECLARE @window_from DATE = '20261217';
DECLARE @window_to   DATE = '20261218';

IF @actor_id IS NULL OR @window_from IS NULL OR @window_to IS NULL
    THROW 50431, N'Q4: parameters must not be NULL.', 1;
IF NOT EXISTS (SELECT 1 FROM scene42.actor WHERE actor_id = @actor_id)
    THROW 50432, N'Q4: actor does not exist.', 1;
IF @window_from > @window_to
    THROW 50430, N'Q4: window_from must not be after window_to.', 1;

SELECT @actor_id AS actor_id, @window_from AS window_from, @window_to AS window_to;
;WITH scene_facts AS (
    SELECT s.scene_id,
           s.scene_number,
           CASE WHEN EXISTS (SELECT 1
                             FROM scene42.scene_character AS sc
                             JOIN scene42.cast_assignment AS ca
                               ON ca.cast_assignment_id = sc.cast_assignment_id
                             WHERE sc.scene_id = s.scene_id
                               AND ca.actor_id = @actor_id) THEN 1 ELSE 0 END AS requires_actor,
           (SELECT COUNT(*)
            FROM scene42.scene_schedule AS ss
            WHERE ss.scene_id = s.scene_id) AS scheduled_parts,
           (SELECT COUNT(*)
            FROM scene42.scene_schedule AS ss
            JOIN scene42.shooting_day AS d ON d.day_id = ss.day_id
            WHERE ss.scene_id = s.scene_id
              AND d.shoot_date BETWEEN @window_from AND @window_to) AS parts_in_window
    FROM scene42.scene AS s
)
SELECT scene_id,
       scene_number,
       requires_actor,
       scheduled_parts,
       parts_in_window,
       CASE
           WHEN scheduled_parts = 0 AND requires_actor = 0 THEN 'UNSCHEDULED_CANDIDATE'
           WHEN scheduled_parts = 0 AND requires_actor = 1 THEN 'UNSCHEDULED_REQUIRES_ACTOR'
           WHEN requires_actor = 1 AND parts_in_window > 0
                AND parts_in_window < scheduled_parts       THEN 'BLOCKED_PARTIALLY_MULTI_PART'
           WHEN requires_actor = 1 AND parts_in_window > 0  THEN 'BLOCKED_AS_SCHEDULED'
           WHEN requires_actor = 0                          THEN 'SCHEDULED_UNAFFECTED_NOT_REQUIRED'
           ELSE                                                  'SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW'
       END AS q4_status,
       CASE WHEN parts_in_window > 0 AND requires_actor = 0 THEN 1 ELSE 0 END AS unaffected_in_window,
       CASE WHEN scheduled_parts = 0 AND requires_actor = 0 THEN 1 ELSE 0 END AS unscheduled_candidate
FROM scene_facts
ORDER BY scene_id;

-- Q6: Same-day multi-scene-part use of crew and equipment, classified.
-- Grain: scene part (schedule_id). The shooting day is derived (scene_schedule.day_id).
-- NOTE: scene_schedule has shoot_order but NO start/end times. This query reports facts
-- and unverified risks; it never claims a proven temporal overlap.
SET NOCOUNT ON;
PRINT 'Q6 - Same-day resource usage (not proven overlap)';

;WITH resource_part AS (
    -- one row per (crew member, scene part): multiple roles on one part collapse to one row
    SELECT 'CREW' AS resource_type,
           x.crew_member_id AS resource_id,
           cm.full_name AS resource_name,
           x.schedule_id
    FROM (SELECT DISTINCT crew_member_id, schedule_id
          FROM scene42.crew_assignment) AS x
    JOIN scene42.crew_member AS cm ON cm.crew_member_id = x.crew_member_id
    UNION ALL
    SELECT 'EQUIPMENT',
           e.equipment_id,
           CONCAT(e.asset_tag, N' ', e.equipment_name),
           eb.schedule_id
    FROM scene42.equipment_booking AS eb
    JOIN scene42.equipment AS e ON e.equipment_id = eb.equipment_id
),
part_detail AS (
    SELECT rp.resource_type, rp.resource_id, rp.resource_name,
           d.day_id, d.shoot_date,
           ss.schedule_id, ss.scene_id, s.scene_number, ss.part_no, ss.shoot_order, ss.location_id,
           LEAD(ss.location_id) OVER (
               PARTITION BY rp.resource_type, rp.resource_id, d.day_id
               ORDER BY ss.shoot_order) AS next_location_id
    FROM resource_part AS rp
    JOIN scene42.scene_schedule AS ss ON ss.schedule_id = rp.schedule_id
    JOIN scene42.shooting_day   AS d  ON d.day_id = ss.day_id
    JOIN scene42.scene          AS s  ON s.scene_id = ss.scene_id
),
hop AS (
    -- attach travel evidence for each consecutive pair (unique on from/to, so no row multiplication)
    SELECT pd.*, lt.travel_minutes
    FROM part_detail AS pd
    LEFT JOIN scene42.location_travel AS lt
           ON lt.from_location_id = pd.location_id
          AND lt.to_location_id   = pd.next_location_id
),
day_summary AS (
    SELECT resource_type, resource_id, resource_name, day_id, shoot_date,
           COUNT(*)                        AS scene_part_count,        -- rows are distinct schedule_id
           COUNT(DISTINCT scene_id)        AS distinct_scene_count,
           COUNT(DISTINCT location_id)     AS distinct_location_count,
           SUM(CASE WHEN next_location_id IS NOT NULL
                     AND next_location_id <> location_id THEN 1 ELSE 0 END) AS location_changes,
           SUM(CASE WHEN next_location_id IS NOT NULL
                     AND next_location_id <> location_id
                     AND travel_minutes IS NULL THEN 1 ELSE 0 END)          AS changes_without_travel_record,
           STRING_AGG(CONVERT(nvarchar(max), CONCAT(scene_number, '.p', part_no, '@L', location_id)), N', ')
               WITHIN GROUP (ORDER BY shoot_order) AS scene_parts
    FROM hop
    GROUP BY resource_type, resource_id, resource_name, day_id, shoot_date
    HAVING COUNT(*) > 1
)
SELECT resource_type, resource_id, resource_name, shoot_date,
       scene_part_count, distinct_scene_count, distinct_location_count,
       CASE WHEN distinct_location_count = 1            THEN 'SAME_LOCATION_MULTI_PART_USE'
            WHEN changes_without_travel_record > 0      THEN 'MULTI_LOCATION_NO_TRAVEL_RECORD'
            ELSE                                             'MULTI_LOCATION_TRAVEL_RECORDED'
       END AS conflict_class,
       CASE WHEN resource_type = 'EQUIPMENT' AND distinct_scene_count > 1 THEN 1 ELSE 0 END AS br07_literal_breach,
       scene_parts
FROM day_summary
ORDER BY resource_type, resource_id, shoot_date;
