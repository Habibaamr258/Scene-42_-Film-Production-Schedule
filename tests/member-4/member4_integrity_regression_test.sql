-- Scene 42 Member 4: integrity and regression tests, SQL Server 2022.
-- Run only on the populated isolated test database. All fixture changes roll back.
SET NOCOUNT ON;
SET XACT_ABORT OFF;
IF DB_NAME() <> N'Scene42_M4_Test' OR @@TRANCOUNT <> 0
    THROW 50500, 'Unsafe test context.', 1;
SELECT SYSDATETIME() AS run_at, DB_NAME() AS database_name, SERVERPROPERTY('ProductVersion') AS engine_version;
BEGIN TRY
BEGIN TRANSACTION;

BEGIN TRY
    INSERT INTO scene42.crew_role(role_name) SELECT role_name FROM scene42.crew_role WHERE crew_role_id=1;
    THROW 50501, 'M4-T01 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 2627 OR ERROR_MESSAGE() NOT LIKE '%uq_crew_role_name%' THROW;
END CATCH;
PRINT 'M4-T01 PASS: Duplicate role rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_member(full_name) VALUES(N' ');
    THROW 50501, 'M4-T02 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%ck_crew_member_name_not_blank%' THROW;
END CATCH;
PRINT 'M4-T02 PASS: Blank crew name rejected.';

BEGIN TRY
    INSERT INTO scene42.equipment(asset_tag,equipment_name,equipment_category) VALUES(' ',N'Probe','OTHER');
    THROW 50501, 'M4-T03 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%ck_equipment_asset_tag_not_blank%' THROW;
END CATCH;
PRINT 'M4-T03 PASS: Blank asset tag rejected.';

BEGIN TRY
    INSERT INTO scene42.equipment(asset_tag,equipment_name,equipment_category) VALUES('TEST-X',N'Probe','INVALID');
    THROW 50501, 'M4-T04 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%ck_equipment_category%' THROW;
END CATCH;
PRINT 'M4-T04 PASS: Invalid category rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_assignment(crew_member_id,schedule_id,crew_role_id) VALUES(1,1,1);
    THROW 50501, 'M4-T05 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 2627 OR ERROR_MESSAGE() NOT LIKE '%uq_crew_assignment_member_schedule_role%' THROW;
END CATCH;
PRINT 'M4-T05 PASS: Duplicate assignment rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_assignment(crew_member_id,schedule_id,crew_role_id) VALUES(-1,1,1);
    THROW 50501, 'M4-T06 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_crew_assignment_member%' THROW;
END CATCH;
PRINT 'M4-T06 PASS: Invalid crew FK rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_assignment(crew_member_id,schedule_id,crew_role_id) VALUES(1,-1,1);
    THROW 50501, 'M4-T07 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_crew_assignment_schedule%' THROW;
END CATCH;
PRINT 'M4-T07 PASS: Invalid schedule FK rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_assignment(crew_member_id,schedule_id,crew_role_id) VALUES(1,1,-1);
    THROW 50501, 'M4-T08 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_crew_assignment_role%' THROW;
END CATCH;
PRINT 'M4-T08 PASS: Invalid role FK rejected.';

BEGIN TRY
    INSERT INTO scene42.equipment_booking(equipment_id,schedule_id) VALUES(1,4);
    THROW 50501, 'M4-T09 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 2627 OR ERROR_MESSAGE() NOT LIKE '%uq_equipment_booking_equipment_schedule%' THROW;
END CATCH;
PRINT 'M4-T09 PASS: Duplicate equipment booking rejected.';

BEGIN TRY
    INSERT INTO scene42.equipment_booking(equipment_id,schedule_id) VALUES(-1,1);
    THROW 50501, 'M4-T10 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_equipment_booking_equipment%' THROW;
END CATCH;
PRINT 'M4-T10 PASS: Invalid equipment FK rejected.';

BEGIN TRY
    INSERT INTO scene42.equipment_booking(equipment_id,schedule_id) VALUES(1,-1);
    THROW 50501, 'M4-T11 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_equipment_booking_schedule%' THROW;
END CATCH;
PRINT 'M4-T11 PASS: Invalid booking schedule FK rejected.';

BEGIN TRY
    INSERT INTO scene42.actor_availability(actor_id,unavailable_from,unavailable_to) VALUES(1,'20261230','20261229');
    THROW 50501, 'M4-T12 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%ck_actor_availability_period%' THROW;
END CATCH;
PRINT 'M4-T12 PASS: Invalid actor dates rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_availability(crew_member_id,unavailable_from,unavailable_to) VALUES(1,'20261230','20261229');
    THROW 50501, 'M4-T13 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%ck_crew_availability_period%' THROW;
END CATCH;
PRINT 'M4-T13 PASS: Invalid crew dates rejected.';

BEGIN TRY
    INSERT INTO scene42.actor_availability(actor_id,unavailable_from,unavailable_to) SELECT TOP(1) actor_id,unavailable_from,unavailable_to FROM scene42.actor_availability;
    THROW 50501, 'M4-T14 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 2627 OR ERROR_MESSAGE() NOT LIKE '%uq_actor_availability_period%' THROW;
END CATCH;
PRINT 'M4-T14 PASS: Duplicate actor period rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_availability(crew_member_id,unavailable_from,unavailable_to) SELECT TOP(1) crew_member_id,unavailable_from,unavailable_to FROM scene42.crew_availability;
    THROW 50501, 'M4-T15 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 2627 OR ERROR_MESSAGE() NOT LIKE '%uq_crew_availability_period%' THROW;
END CATCH;
PRINT 'M4-T15 PASS: Duplicate crew period rejected.';

BEGIN TRY
    INSERT INTO scene42.actor_availability(actor_id,unavailable_from,unavailable_to) VALUES(-1,'20261230','20261230');
    THROW 50501, 'M4-T16 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_actor_availability_actor%' THROW;
END CATCH;
PRINT 'M4-T16 PASS: Invalid actor FK rejected.';

BEGIN TRY
    INSERT INTO scene42.crew_availability(crew_member_id,unavailable_from,unavailable_to) VALUES(-1,'20261230','20261230');
    THROW 50501, 'M4-T17 FAIL: unexpectedly accepted.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 547 OR ERROR_MESSAGE() NOT LIKE '%fk_crew_availability_member%' THROW;
END CATCH;
PRINT 'M4-T17 PASS: Invalid crew availability FK rejected.';

IF (SELECT COUNT(*) FROM scene42.crew_member WHERE full_name=N'Mohamed Ali') <> 2
 THROW 50502, 'T18 duplicate names failed.', 1;
PRINT 'M4-T18 PASS: duplicate names retained.';
IF (SELECT COUNT(*) FROM scene42.crew_assignment WHERE crew_member_id=8 AND schedule_id=6) <> 2
 THROW 50502, 'T19 multiple roles failed.', 1;
PRINT 'M4-T19 PASS: multiple roles retained.';
DECLARE @actor_id INT=1, @window_from DATE='20261217', @window_to DATE='20261218';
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
INTO #q4
FROM scene_facts
;
IF (SELECT COUNT(*) FROM #q4) <> 20 OR NOT EXISTS(SELECT 1 FROM #q4 WHERE scene_id=13 AND q4_status='BLOCKED_PARTIALLY_MULTI_PART') OR NOT EXISTS(SELECT 1 FROM #q4 WHERE scene_id=16 AND unaffected_in_window=1) OR NOT EXISTS(SELECT 1 FROM #q4 WHERE scene_id=19 AND q4_status='UNSCHEDULED_REQUIRES_ACTOR') OR (SELECT COUNT(*) FROM #q4 WHERE unscheduled_candidate=1) <> 3
 THROW 50502, 'T20 Q4 baseline failed.', 1;
PRINT 'M4-T20 PASS: Q4 baseline.';
SET @window_from='20261210'; SET @window_to='20261211';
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
INTO #q4_edge
FROM scene_facts
;
IF NOT EXISTS(SELECT 1 FROM #q4_edge WHERE scene_id=2 AND q4_status='BLOCKED_AS_SCHEDULED')
 THROW 50502, 'T21 fully blocked scene failed.', 1;
PRINT 'M4-T21 PASS: fully blocked scene.';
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
INTO #q6
FROM day_summary
;
IF (SELECT COUNT(*) FROM #q6) <> 15 OR (SELECT COUNT(*) FROM #q6 WHERE resource_type='CREW') <> 7 OR (SELECT COUNT(*) FROM #q6 WHERE br07_literal_breach=1) <> 8 OR (SELECT COUNT(*) FROM #q6 WHERE conflict_class='SAME_LOCATION_MULTI_PART_USE') <> 8 OR (SELECT COUNT(*) FROM #q6 WHERE conflict_class='MULTI_LOCATION_TRAVEL_RECORDED') <> 7 OR EXISTS(SELECT 1 FROM #q6 WHERE resource_type='CREW' AND resource_id=8 AND shoot_date='20261212')
 THROW 50502, 'T22 Q6 baseline failed.', 1;
PRINT 'M4-T22 PASS: Q6 baseline and role deduplication.';
-- Simulate missing travel evidence without changing persistent upstream data.
DELETE FROM scene42.location_travel WHERE from_location_id=1 AND to_location_id=6;
IF @@ROWCOUNT <> 1 THROW 50502, 'Missing travel fixture.', 1;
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
INTO #q6_edge
FROM day_summary
;
IF NOT EXISTS(SELECT 1 FROM #q6_edge WHERE resource_type='CREW' AND resource_id=1 AND shoot_date='20261210' AND conflict_class='MULTI_LOCATION_NO_TRAVEL_RECORD')
 THROW 50502, 'T23 missing travel failed.', 1;
PRINT 'M4-T23 PASS: missing travel classified.';
SELECT DISTINCT a.actor_id, a.full_name, ss.schedule_id, s.scene_number, d.shoot_date
INTO #v24
FROM scene42.actor_availability AS av
JOIN scene42.actor             AS a  ON a.actor_id = av.actor_id
JOIN scene42.cast_assignment   AS ca ON ca.actor_id = av.actor_id
JOIN scene42.scene_character   AS sc ON sc.cast_assignment_id = ca.cast_assignment_id
JOIN scene42.scene_schedule    AS ss ON ss.scene_id = sc.scene_id
JOIN scene42.shooting_day      AS d  ON d.day_id = ss.day_id
JOIN scene42.scene             AS s  ON s.scene_id = ss.scene_id
WHERE d.shoot_date BETWEEN av.unavailable_from AND av.unavailable_to;
IF (SELECT COUNT(*) FROM #v24) <> 14 THROW 50502, 'T24 validation count failed.', 1;
PRINT 'M4-T24 PASS: validation count 14.';
SELECT DISTINCT cm.crew_member_id, cm.full_name, ss.schedule_id, s.scene_number, d.shoot_date
INTO #v25
FROM scene42.crew_availability AS av
JOIN scene42.crew_member       AS cm  ON cm.crew_member_id = av.crew_member_id
JOIN scene42.crew_assignment   AS cas ON cas.crew_member_id = av.crew_member_id
JOIN scene42.scene_schedule    AS ss  ON ss.schedule_id = cas.schedule_id
JOIN scene42.shooting_day      AS d   ON d.day_id = ss.day_id
JOIN scene42.scene             AS s   ON s.scene_id = ss.scene_id
WHERE d.shoot_date BETWEEN av.unavailable_from AND av.unavailable_to;
IF (SELECT COUNT(*) FROM #v25) <> 12 THROW 50502, 'T25 validation count failed.', 1;
PRINT 'M4-T25 PASS: validation count 12.';
SELECT e.equipment_id, e.asset_tag, d.shoot_date,
       COUNT(DISTINCT ss.scene_id) AS distinct_scenes
INTO #v26
FROM scene42.equipment_booking AS eb
JOIN scene42.equipment      AS e  ON e.equipment_id = eb.equipment_id
JOIN scene42.scene_schedule AS ss ON ss.schedule_id = eb.schedule_id
JOIN scene42.shooting_day   AS d  ON d.day_id = ss.day_id
GROUP BY e.equipment_id, e.asset_tag, d.shoot_date
HAVING COUNT(DISTINCT ss.scene_id) > 1;
IF (SELECT COUNT(*) FROM #v26) <> 8 THROW 50502, 'T26 validation count failed.', 1;
PRINT 'M4-T26 PASS: validation count 8.';

-- Explicitly prove overlapping, non-identical periods can be inserted.
INSERT INTO scene42.actor_availability(actor_id,unavailable_from,unavailable_to) VALUES(1,'20990101','20990103'),(1,'20990102','20990104');
INSERT INTO scene42.crew_availability(crew_member_id,unavailable_from,unavailable_to) VALUES(1,'20990101','20990103'),(1,'20990102','20990104');
PRINT 'M4-T27 PASS: overlapping periods accepted.';
ROLLBACK TRANSACTION;
IF @@TRANCOUNT <> 0 OR NOT EXISTS(SELECT 1 FROM scene42.location_travel WHERE from_location_id=1 AND to_location_id=6) OR EXISTS(SELECT 1 FROM scene42.actor_availability WHERE unavailable_from='20990101') OR EXISTS(SELECT 1 FROM scene42.crew_availability WHERE unavailable_from='20990101') OR (SELECT COUNT(*) FROM scene42.crew_role)<>10 OR (SELECT COUNT(*) FROM scene42.crew_member)<>15 OR (SELECT COUNT(*) FROM scene42.crew_assignment)<>30 OR (SELECT COUNT(*) FROM scene42.equipment)<>15 OR (SELECT COUNT(*) FROM scene42.equipment_booking)<>30 OR (SELECT COUNT(*) FROM scene42.actor_availability)<>15 OR (SELECT COUNT(*) FROM scene42.crew_availability)<>15
 THROW 50502, 'T28 rollback baseline failed.', 1;
PRINT 'M4-T28 PASS: rollback restored fixture counts and travel row.';
SELECT 28 AS passed_tests, 0 AS failed_tests, 28 AS total_tests;
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
