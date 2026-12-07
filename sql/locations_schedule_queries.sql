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

/*find scenes that have not been scheduled yet*/
/*Q5:Any scenes that aren't scheduled for any shooting day yet?*/
SELECT s.scene_id
FROM scene42.scene s
LEFT JOIN scene42.scene_schedule ss ON ss.scene_id = s.scene_id
WHERE ss.schedule_id IS NULL;

/*count scenes per location and shooting day*/
/*Q7:How many scenes are filmed at each location and each shooting day?*/
SELECT l.name, d.shoot_date, COUNT(ss.scene_id) AS scenes_count
FROM scene42.scene_schedule ss
JOIN scene42.location l    ON l.location_id = ss.location_id
JOIN scene42.shooting_day d ON d.day_id = ss.day_id
GROUP BY l.name, d.shoot_date
ORDER BY d.shoot_date, l.name;