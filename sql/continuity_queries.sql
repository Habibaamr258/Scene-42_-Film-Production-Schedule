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
