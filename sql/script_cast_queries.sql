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