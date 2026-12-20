-- Scene 42 - Member 2
-- Regression tests for the updated integrated dataset.
-- Requires Member 2 and Member 3 sample data.

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'Scene42_M2_BuildTest'
    THROW 51200, 'Incorrect regression test database.', 1;

SELECT
    SYSDATETIME() AS run_at,
    DB_NAME() AS database_name,
    SERVERPROPERTY('ProductVersion') AS engine_version;

-- Calculate distinct shooting days per actor.

;WITH actor_days AS (
    SELECT
        ca.actor_id,
        COUNT(DISTINCT d.shoot_date) AS shooting_days
    FROM scene42.cast_assignment AS ca
    JOIN scene42.scene_character AS sc
        ON sc.cast_assignment_id = ca.cast_assignment_id
    JOIN scene42.scene_schedule AS ss
        ON ss.scene_id = sc.scene_id
    JOIN scene42.shooting_day AS d
        ON d.day_id = ss.day_id
    GROUP BY ca.actor_id
)
SELECT
    a.actor_id,
    a.full_name,
    COALESCE(ad.shooting_days, 0) AS shooting_days
INTO #actor_totals
FROM scene42.actor AS a
LEFT JOIN actor_days AS ad
    ON ad.actor_id = a.actor_id;

-- T18: Actors without scheduled shooting days.

IF (
    SELECT COUNT(*)
    FROM #actor_totals
    WHERE shooting_days = 0
      AND actor_id IN (16, 17)
) <> 2
    THROW 51218, 'T18 FAIL: Zero-day actors.', 1;

PRINT 'T18 PASS: Both zero-day actors detected.';

-- T19: Duplicate actor names remain distinct.

IF NOT EXISTS (
    SELECT 1 FROM #actor_totals
    WHERE actor_id = 1
      AND full_name = N'Omar Adel'
      AND shooting_days = 7
)
OR NOT EXISTS (
    SELECT 1 FROM #actor_totals
    WHERE actor_id = 17
      AND full_name = N'Omar Adel'
      AND shooting_days = 0
)
    THROW 51219, 'T19 FAIL: Duplicate actor names.', 1;

PRINT 'T19 PASS: Duplicate actor names handled.';

-- T20: Multi-day scene.

IF (
    SELECT COUNT(DISTINCT day_id)
    FROM scene42.scene_schedule
    WHERE scene_id = 13
) <> 2
    THROW 51220, 'T20 FAIL: Multi-day scene.', 1;

PRINT 'T20 PASS: Scene 13 spans two shooting days.';

-- T21: Multi-day casting totals.

IF NOT EXISTS (
    SELECT 1 FROM #actor_totals
    WHERE actor_id = 1 AND shooting_days = 7
)
    THROW 51221, 'T21 FAIL: Actor shooting days.', 1;

PRINT 'T21 PASS: Actor 1 has seven shooting days.';

-- T22: Duplicate appearances on the same day.

IF NOT EXISTS (
    SELECT 1 FROM #actor_totals
    WHERE actor_id = 15 AND shooting_days = 3
)
    THROW 51222, 'T22 FAIL: Shooting-day deduplication.', 1;

PRINT 'T22 PASS: Actor 15 has three distinct days.';

-- T23: Unscheduled scenes.

IF (
    SELECT COUNT(*)
    FROM scene42.scene AS s
    WHERE NOT EXISTS (
        SELECT 1
        FROM scene42.scene_schedule AS ss
        WHERE ss.scene_id = s.scene_id
    )
) <> 4
    THROW 51223, 'T23 FAIL: Unscheduled scenes.', 1;

PRINT 'T23 PASS: Four unscheduled scenes.';

-- T24: Scenes without cast.

IF (
    SELECT COUNT(*)
    FROM scene42.scene AS s
    WHERE NOT EXISTS (
        SELECT 1
        FROM scene42.scene_character AS sc
        WHERE sc.scene_id = s.scene_id
    )
) <> 2
    THROW 51224, 'T24 FAIL: Scenes without cast.', 1;

PRINT 'T24 PASS: Two scenes without cast.';

-- T25: Verify Member 2 sample counts.

IF (SELECT COUNT(*) FROM scene42.script) <> 1
OR (SELECT COUNT(*) FROM scene42.scene) <> 20
OR (SELECT COUNT(*) FROM scene42.character) <> 15
OR (SELECT COUNT(*) FROM scene42.actor) <> 17
OR (SELECT COUNT(*) FROM scene42.cast_assignment) <> 18
OR (SELECT COUNT(*) FROM scene42.scene_character) <> 48
    THROW 51225, 'T25 FAIL: Incorrect dataset counts.', 1;

PRINT 'T25 PASS: All 119 Member 2 records verified.';

DROP TABLE #actor_totals;

SELECT
    8 AS passed_tests,
    0 AS failed_tests,
    8 AS total_tests;

PRINT 'ALL REGRESSION TESTS PASSED.';