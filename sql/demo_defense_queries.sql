-- ============================================================================
-- Scene 42 — All Official Queries (Q1–Q9) in ONE File for SSMS
-- No SQLCMD Mode needed: just open in SSMS and press F5 (or highlight any Q).
-- ============================================================================
USE Scene42;
GO
SET NOCOUNT ON;
GO

-- ############################################################################
-- MEMBER 2 (Script & Cast): Q1 & Q8
-- ############################################################################
-- Scene 42 | Member 2 | SQL Server 2022
-- Requires Member 2 and Member 3 schema and sample data.
SET NOCOUNT ON;

-- Q1: Which scenes require a given actor on a given shooting date?
-- One row per scene, even if the actor plays multiple characters or parts.
PRINT 'Q1 - Required scenes for actor 1 on 2026-12-10';
DECLARE @actor_id INT = 1;
DECLARE @shoot_date DATE = '20261210';
SELECT s.scene_id, s.scene_number, s.heading, a.full_name, @shoot_date AS shoot_date
FROM scene42.scene AS s
CROSS JOIN scene42.actor AS a
WHERE a.actor_id = @actor_id
  AND EXISTS (
      SELECT 1 FROM scene42.scene_character AS sc
      JOIN scene42.cast_assignment AS ca ON ca.cast_assignment_id = sc.cast_assignment_id
      WHERE sc.scene_id = s.scene_id AND ca.actor_id = a.actor_id
  )
  AND EXISTS (
      SELECT 1 FROM scene42.scene_schedule AS ss
      JOIN scene42.shooting_day AS d ON d.day_id = ss.day_id
      WHERE ss.scene_id = s.scene_id AND d.shoot_date = @shoot_date
  )
ORDER BY s.scene_id;
GO

-- Q8a: Cast list per scene, including scenes with no cast.
PRINT 'Q8a - Cast list per scene';
SELECT s.scene_id, s.scene_number, c.character_name, a.full_name AS actor_name,
       ca.version_label, sc.is_speaking
FROM scene42.scene AS s
LEFT JOIN scene42.scene_character AS sc ON sc.scene_id = s.scene_id
LEFT JOIN scene42.cast_assignment AS ca ON ca.cast_assignment_id = sc.cast_assignment_id
LEFT JOIN scene42.character AS c ON c.character_id = ca.character_id
LEFT JOIN scene42.actor AS a ON a.actor_id = ca.actor_id
ORDER BY s.scene_id, c.character_name, a.actor_id, ca.cast_assignment_id;

-- Q8b: Rank actors by distinct scheduled shooting days.
-- Include actors with zero scheduled days.
-- Scene-level casting applies to all scheduled parts.

PRINT 'Q8b - Actor ranking by scheduled shooting days';

;WITH actor_days AS (
    SELECT
        ca.actor_id,
        COUNT(DISTINCT d.shoot_date) AS shooting_days
    FROM scene42.cast_assignment AS ca
    INNER JOIN scene42.scene_character AS sc
        ON sc.cast_assignment_id = ca.cast_assignment_id
    INNER JOIN scene42.scene_schedule AS ss
        ON ss.scene_id = sc.scene_id
    INNER JOIN scene42.shooting_day AS d
        ON d.day_id = ss.day_id
    GROUP BY ca.actor_id
),
actor_totals AS (
    SELECT
        a.actor_id,
        a.full_name,
        COALESCE(ad.shooting_days, 0) AS shooting_days
    FROM scene42.actor AS a
    LEFT JOIN actor_days AS ad
        ON ad.actor_id = a.actor_id
)
SELECT
    DENSE_RANK() OVER (
        ORDER BY shooting_days DESC
    ) AS actor_rank,
    actor_id,
    full_name,
    shooting_days
FROM actor_totals
ORDER BY shooting_days DESC, actor_id;
GO

-- ############################################################################
-- MEMBER 3 (Locations, Permits & Schedule): Q2, Q5 & Q7
-- ############################################################################
/* Member 3: Locations, Permits & Schedule queries */
/* pdf query (project description): Q2 */
/*find the shooting days on which the permit of a given location has expired*/
/*Q2:On which shooting days has the permit of location L expired?*/
/*A day counts as expired when no permit of the location covers that date and a permit of the location ended before it*/
SELECT l.name AS location_name,
       d.shoot_date,
       (SELECT MAX(p.valid_to)
        FROM scene42.permit p
        WHERE p.location_id = l.location_id
          AND p.valid_to < d.shoot_date) AS permit_expired_on
FROM scene42.shooting_day d
CROSS JOIN scene42.location l
WHERE l.location_id = 8
  AND NOT EXISTS (
      SELECT 1
      FROM scene42.permit p
      WHERE p.location_id = l.location_id
        AND d.shoot_date BETWEEN p.valid_from AND p.valid_to
  )
  AND EXISTS (
      SELECT 1
      FROM scene42.permit p2
      WHERE p2.location_id = l.location_id
        AND p2.valid_to < d.shoot_date
  )
ORDER BY d.shoot_date;

/*Team queries*/

/*find scheduled scenes at locations without a valid permit*/
/*Q2:What are the shooting days scheduled at a location without a valid permit for that day?*/
SELECT l.name, d.shoot_date, ss.scene_id, ss.part_no
FROM scene42.scene_schedule ss
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
JOIN scene42.location l    ON l.location_id = ss.location_id
WHERE NOT EXISTS (
    SELECT 1
    FROM scene42.permit p
    WHERE p.location_id = ss.location_id
      AND d.shoot_date BETWEEN p.valid_from AND p.valid_to
)
ORDER BY d.shoot_date;
GO

/*find scenes that have not been scheduled yet*/
/*Q5:Any scenes that aren't scheduled for any shooting day yet?*/
SELECT s.scene_id
FROM scene42.scene s
LEFT JOIN scene42.scene_schedule ss ON ss.scene_id = s.scene_id
WHERE ss.schedule_id IS NULL;
GO

/*count scenes per location and shooting day*/
/*Q7:How many scenes are filmed at each location and each shooting day?*/
SELECT l.name, d.shoot_date, COUNT(ss.scene_id) AS scenes_count
FROM scene42.scene_schedule ss
JOIN scene42.location l    ON l.location_id = ss.location_id
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
GROUP BY l.name, d.shoot_date
ORDER BY d.shoot_date, l.name;
GO

-- ############################################################################
-- MEMBER 4 (Crew, Equipment & Availability): Q4 & Q6
-- ############################################################################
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
GO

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
GO

-- ############################################################################
-- MEMBER 5 (Continuity): Q3 & Q3b
-- ############################################################################
-- =============================================
-- Project: Scene 42 - Film Production Schedule
-- Member 5: Continuity queries
-- =============================================

-- Q3: Props used in scenes shot on different days (continuity).
-- COUNT(DISTINCT shoot_date) so two scenes on the same day count as one day.
-- A scene shot over two days (scene_schedule parts) counts both days.
SELECT i.item_id,
       i.item_name,
       COUNT(DISTINCT d.shoot_date) AS shooting_days,
       COUNT(DISTINCT u.scene_id)   AS scene_count
FROM scene42.item AS i
JOIN scene42.scene_item_use AS u  ON u.item_id  = i.item_id
JOIN scene42.scene_schedule AS ss ON ss.scene_id = u.scene_id
JOIN scene42.shooting_day   AS d  ON d.day_id    = ss.day_id
WHERE i.item_type = 'PROP'
GROUP BY i.item_id, i.item_name
HAVING COUNT(DISTINCT d.shoot_date) > 1
ORDER BY shooting_days DESC, i.item_id;

-- Q3b (supplementary): same question for costumes.
SELECT i.item_id,
       i.item_name,
       COUNT(DISTINCT d.shoot_date) AS shooting_days,
       COUNT(DISTINCT u.scene_id)   AS scene_count
FROM scene42.item AS i
JOIN scene42.scene_item_use AS u  ON u.item_id  = i.item_id
JOIN scene42.scene_schedule AS ss ON ss.scene_id = u.scene_id
JOIN scene42.shooting_day   AS d  ON d.day_id    = ss.day_id
WHERE i.item_type = 'COSTUME'
GROUP BY i.item_id, i.item_name
HAVING COUNT(DISTINCT d.shoot_date) > 1
ORDER BY shooting_days DESC, i.item_id;
GO

-- ############################################################################
-- MEMBER 6 (Integration — Full Call Sheet): Q9
-- ############################################################################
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
GO
