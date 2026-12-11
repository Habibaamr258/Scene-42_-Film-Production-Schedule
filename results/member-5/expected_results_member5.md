# Member 5 — Expected results (written before running)

Data: items 1-18, 37 scene_item_use rows, M3 schedule (17 rows).

## Q3 — Props used in scenes shot on different days

| item_id | item_name | shooting_days | scene_count |
|---|---|---|---|
| 1 | Wristwatch | 3 | 3 |
| 9 | Case file | 3 | 3 |
| 15 | Wedding ring | 3 | 4 |
| 17 | Glass | 3 | 2 |
| 4 | Notebook | 2 | 1 |
| 7 | Phone | 2 | 2 |
| 10 | Reading glasses | 2 | 2 |
| 14 | Old photograph | 2 | 2 |

Not in result: 2 Glass (1 day), 5 Bag and 18 Safe house key (unscheduled scenes), 6 Briefcase and 11 Coffee cup (1 day), 16 Umbrella (unused).

## Q3b — Costumes used in scenes shot on different days

| item_id | item_name | shooting_days | scene_count |
|---|---|---|---|
| 3 | Jacket | 3 | 3 |
| 8 | Red scarf | 3 | 2 |
| 13 | Dark suit | 3 | 3 |

Not in result: 12 Hospital gown (1 scene).

## Open decision
Notebook (1 scene, 2 days because scene 13 has two parts) appears in Q3. To exclude it, add `AND COUNT(DISTINCT u.scene_id) > 1` to HAVING.


## Actual execution

- Date: 2026-12-11
- Server: Microsoft SQL Server 2022 (RTM) - 16.0.1000.6 (X64), Express Edition (see `sql_server_version.txt`)
- Order run: 01_skeleton, 02_script_cast, 03_locations_schedule, 04_crew_equipment_availability, script_cast_data, locations_schedule_data, crew_equipment_data, 05_continuity, continuity_data
- Data loaded: item 18 rows, scene_item_use 37 rows (matches the expected counts above)
- Q3: 8 rows, identical to the expected table above (same rows, same order). See `query_results.txt`.
- Q3b: 3 rows, identical to the expected table above. See `query_results.txt`.
- Tests: T01-T10 passed, 0 failed. See `test_results.txt`.

Open decision above is still pending the team's answer (Notebook in Q3).
