# Scene 42 - Expected results (Member 6)

**How these were produced:** derived from the sample-data files in `data/` with a script that re-implements each query's logic. They were NOT copied from SQL Server output, so they are an independent check.
**How to use:** run the build (`run_all.bat`), then compare each query with the actual output saved in `outputs/`. Any difference means a bug in the query, the data, or this file - investigate before trusting either.
Order of rows follows each query's ORDER BY. Date values are shown as YYYY-MM-DD.

## Q1 - Scenes that need actor 1 (Omar Adel) on 2026-12-10
- Query source: `sql/script_cast_queries.sql (M2)`
- Parameters: actor_id = 1, date = 2026-12-10
- Note: Scene 1 is scheduled that day but has no cast rows, so it must NOT appear.

| scene_id | scene_number | heading |
|---|---|---|
| 2 | 2 | EXT. CAIRO TOWER - DAY |
| 3 | 3 | INT. INVESTIGATION OFFICE - DAY |

## Q2a - Days on which the permit of location 8 has expired
- Query source: `sql/locations_schedule_queries.sql (M3)`
- Parameters: location_id = 8 (Garden City Street)

| location_name | shoot_date | permit_expired_on |
|---|---|---|
| Garden City Street | 2026-12-19 | 2026-12-18 |
| Garden City Street | 2026-12-20 | 2026-12-18 |
| Garden City Street | 2026-12-21 | 2026-12-18 |
| Garden City Street | 2026-12-22 | 2026-12-18 |
| Garden City Street | 2026-12-23 | 2026-12-18 |
| Garden City Street | 2026-12-24 | 2026-12-18 |

## Q2b - Scheduled scenes at a location without a valid permit
- Query source: `sql/locations_schedule_queries.sql (M3)`
- Parameters: none
- Note: Includes a permit that is expired AND a permit that is not yet valid (decision Q05: reported, not blocked).

| name | shoot_date | scene_id | part_no |
|---|---|---|---|
| Garden City Street | 2026-12-19 | 17 | 1 |
| Abdeen Palace | 2026-12-20 | 14 | 1 |

## Q3 - Props used in scenes shot on different days
- Query source: `sql/continuity_queries.sql (M5)`
- Parameters: none
- Note: shooting_days = distinct shoot dates; scene_count = distinct scheduled scenes using the item.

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

## Q3b - Same question for costumes
- Query source: `sql/continuity_queries.sql (M5)`
- Parameters: none

| item_id | item_name | shooting_days | scene_count |
|---|---|---|---|
| 3 | Jacket | 3 | 3 |
| 8 | Red scarf | 3 | 2 |
| 13 | Dark suit | 3 | 3 |

## Q4 - Which scenes can still be shot if actor 1 is unavailable 2026-12-17 to 2026-12-18?
- Query source: `sql/crew_equipment_queries.sql (M4)`
- Parameters: actor_id = 1, window 2026-12-17 .. 2026-12-18
- Note: Scene 13 is two parts (16 Dec and 17 Dec): only part 2 falls in the window, so it is BLOCKED_PARTIALLY_MULTI_PART.

| scene_id | scene_number | requires_actor | scheduled_parts | parts_in_window | q4_status | unaffected_in_window | unscheduled_candidate |
|---|---|---|---|---|---|---|---|
| 1 | 1 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 2 | 2 | 1 | 1 | 0 | SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW | 0 | 0 |
| 3 | 3 | 1 | 1 | 0 | SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW | 0 | 0 |
| 4 | 4 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 5 | 5 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 6 | 6 | 1 | 1 | 0 | SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW | 0 | 0 |
| 7 | 7 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 8 | 8 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 9 | 9 | 1 | 1 | 0 | SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW | 0 | 0 |
| 10 | 10 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 11 | 11 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 12 | 12 | 1 | 1 | 0 | SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW | 0 | 0 |
| 13 | 13 | 1 | 2 | 1 | BLOCKED_PARTIALLY_MULTI_PART | 0 | 0 |
| 14 | 14 | 0 | 1 | 0 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 0 | 0 |
| 15 | 15 | 0 | 0 | 0 | UNSCHEDULED_CANDIDATE | 0 | 1 |
| 16 | 16 | 0 | 1 | 1 | SCHEDULED_UNAFFECTED_NOT_REQUIRED | 1 | 0 |
| 17 | 17 | 1 | 1 | 0 | SCHEDULED_UNAFFECTED_OUTSIDE_WINDOW | 0 | 0 |
| 18 | 18 | 0 | 0 | 0 | UNSCHEDULED_CANDIDATE | 0 | 1 |
| 19 | 19 | 1 | 0 | 0 | UNSCHEDULED_REQUIRES_ACTOR | 0 | 0 |
| 20 | 20 | 0 | 0 | 0 | UNSCHEDULED_CANDIDATE | 0 | 1 |

## Q5 - Scenes not scheduled yet
- Query source: `sql/locations_schedule_queries.sql (M3)`
- Parameters: none

| scene_id |
|---|
| 15 |
| 18 |
| 19 |
| 20 |

## Q6 - Same-day multi-scene-part use of crew and equipment
- Query source: `sql/crew_equipment_queries.sql (M4)`
- Parameters: none
- Note: Reports facts and risks only; the database does NOT block equipment used in two scenes on one day (UNIQUE is per scene part).

| resource_type | resource_id | resource_name | shoot_date | scene_part_count | distinct_scene_count | distinct_location_count | conflict_class | br07_literal_breach | scene_parts |
|---|---|---|---|---|---|---|---|---|---|
| CREW | 1 | Hossam Fahmy | 2026-12-10 | 3 | 3 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 0 | 1.p1@L1, 2.p1@L1, 3.p1@L6 |
| CREW | 2 | Nadia Kamel | 2026-12-10 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 0 | 1.p1@L1, 2.p1@L1 |
| CREW | 4 | Rana Mahdy | 2026-12-11 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 0 | 4.p1@L6, 5.p1@L6 |
| CREW | 6 | Mohamed Ali | 2026-12-12 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 0 | 6.p1@L3, 7.p1@L3 |
| CREW | 8 | Heba Sherif | 2026-12-14 | 2 | 2 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 0 | 10.p1@L6, 11.p1@L5 |
| CREW | 9 | Samer Lotfy | 2026-12-13 | 2 | 2 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 0 | 8.p1@L2, 9.p1@L1 |
| CREW | 14 | Lamia Fouad | 2026-12-14 | 2 | 2 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 0 | 10.p1@L6, 11.p1@L5 |
| EQUIPMENT | 1 | CAM-A01 ARRI Alexa Mini A | 2026-12-11 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 1 | 4.p1@L6, 5.p1@L6 |
| EQUIPMENT | 4 | LGT-01 LED Panel Kit | 2026-12-10 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 1 | 1.p1@L1, 2.p1@L1 |
| EQUIPMENT | 5 | LGT-02 HMI 4K Set | 2026-12-12 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 1 | 6.p1@L3, 7.p1@L3 |
| EQUIPMENT | 6 | SND-01 Sound Kit A | 2026-12-11 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 1 | 4.p1@L6, 5.p1@L6 |
| EQUIPMENT | 8 | GRP-01 Dolly and Track | 2026-12-13 | 2 | 2 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 1 | 8.p1@L2, 9.p1@L1 |
| EQUIPMENT | 11 | VEH-02 Generator Van | 2026-12-10 | 2 | 2 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 1 | 2.p1@L1, 3.p1@L6 |
| EQUIPMENT | 12 | VEH-03 Picture Car 1970s Sedan | 2026-12-14 | 2 | 2 | 2 | MULTI_LOCATION_TRAVEL_RECORDED | 1 | 10.p1@L6, 11.p1@L5 |
| EQUIPMENT | 14 | OTH-01 Makeup Trailer | 2026-12-12 | 2 | 2 | 1 | SAME_LOCATION_MULTI_PART_USE | 1 | 6.p1@L3, 7.p1@L3 |

## Q7 - Scenes per location and shooting day
- Query source: `sql/locations_schedule_queries.sql (M3)`
- Parameters: none

| name | shoot_date | scenes_count |
|---|---|---|
| Cairo Tower Rooftop | 2026-12-10 | 2 |
| Studio Misr | 2026-12-10 | 1 |
| Studio Misr | 2026-12-11 | 2 |
| Maadi Villa | 2026-12-12 | 2 |
| Cairo Tower Rooftop | 2026-12-13 | 1 |
| Nile Corniche Bridge | 2026-12-13 | 1 |
| Giza Desert Road | 2026-12-14 | 1 |
| Studio Misr | 2026-12-14 | 1 |
| Giza Desert Road | 2026-12-15 | 1 |
| Maadi Villa | 2026-12-16 | 1 |
| Maadi Villa | 2026-12-17 | 1 |
| Garden City Street | 2026-12-18 | 1 |
| Garden City Street | 2026-12-19 | 1 |
| Abdeen Palace | 2026-12-20 | 1 |

## Q8a - Cast list per scene (including scenes with no cast)
- Query source: `sql/script_cast_queries.sql (M2)`
- Parameters: none
- Note: Scenes 1 and 20 have no cast rows, so they show NULLs. Scene 7 uses the YOUNG version of Adam played by Karim Hany.

| scene_id | scene_number | character_name | actor_name | version_label | is_speaking |
|---|---|---|---|---|---|
| 1 | 1 |  |  |  |  |
| 2 | 2 | Adam | Omar Adel | MAIN | 1 |
| 2 | 2 | Laila | Sara Khaled | MAIN | 1 |
| 3 | 3 | Adam | Omar Adel | MAIN | 1 |
| 3 | 3 | Karim | Ahmed Nabil | MAIN | 1 |
| 3 | 3 | Mariam | Mona Samir | MAIN | 0 |
| 4 | 4 | Hassan | Khaled Amin | MAIN | 1 |
| 4 | 4 | Karim | Ahmed Nabil | MAIN | 1 |
| 4 | 4 | Laila | Sara Khaled | MAIN | 1 |
| 5 | 5 | Karim | Ahmed Nabil | MAIN | 0 |
| 5 | 5 | Nour | Yara Mostafa | MAIN | 1 |
| 6 | 6 | Adam | Omar Adel | MAIN | 1 |
| 6 | 6 | Mariam | Mona Samir | MAIN | 1 |
| 6 | 6 | Salma | Dina Ashraf | MAIN | 1 |
| 7 | 7 | Adam | Karim Hany | YOUNG | 1 |
| 7 | 7 | Hana | Hana Wael | MAIN | 0 |
| 7 | 7 | Youssef | Youssef Ali | MAIN | 1 |
| 8 | 8 | Dalia | Habiba Hassan | MAIN | 1 |
| 8 | 8 | Laila | Sara Khaled | MAIN | 1 |
| 9 | 9 | Adam | Omar Adel | MAIN | 1 |
| 9 | 9 | Farid | Mohamed Tarek | MAIN | 1 |
| 10 | 10 | Adam | Khaled Amin | OLD | 1 |
| 10 | 10 | Hana | Hana Wael | MAIN | 1 |
| 10 | 10 | Mariam | Mona Samir | MAIN | 1 |
| 11 | 11 | Karim | Tarek Magdy | DOUBLE | 0 |
| 11 | 11 | Mahmoud | Mahmoud Fathy | MAIN | 1 |
| 12 | 12 | Adam | Omar Adel | MAIN | 1 |
| 12 | 12 | Karim | Tarek Magdy | DOUBLE | 0 |
| 12 | 12 | Tarek | Tarek Magdy | MAIN | 1 |
| 13 | 13 | Adam | Omar Adel | MAIN | 1 |
| 13 | 13 | Karim | Ahmed Nabil | MAIN | 1 |
| 13 | 13 | Laila | Sara Khaled | MAIN | 1 |
| 13 | 13 | Rania | Rania Amr | MAIN | 0 |
| 13 | 13 | Salma | Dina Ashraf | MAIN | 1 |
| 14 | 14 | Farid | Mohamed Tarek | MAIN | 1 |
| 14 | 14 | Hassan | Khaled Amin | MAIN | 1 |
| 14 | 14 | Mahmoud | Mahmoud Fathy | MAIN | 1 |
| 15 | 15 | Nour | Yara Mostafa | MAIN | 1 |
| 15 | 15 | Omar | Karim Hany | MAIN | 1 |
| 16 | 16 | Dalia | Habiba Hassan | MAIN | 1 |
| 16 | 16 | Laila | Sara Khaled | MAIN | 1 |
| 16 | 16 | Rania | Rania Amr | MAIN | 1 |
| 17 | 17 | Adam | Omar Adel | MAIN | 1 |
| 17 | 17 | Tarek | Tarek Magdy | MAIN | 1 |
| 18 | 18 | Farid | Mohamed Tarek | MAIN | 1 |
| 18 | 18 | Karim | Ahmed Nabil | MAIN | 1 |
| 18 | 18 | Mahmoud | Mahmoud Fathy | MAIN | 1 |
| 19 | 19 | Adam | Omar Adel | MAIN | 1 |
| 19 | 19 | Mariam | Mona Samir | MAIN | 1 |
| 20 | 20 |  |  |  |  |

## Q8b - Actors ranked by distinct scheduled shooting days
- Query source: `sql/script_cast_queries.sql (M2)`
- Parameters: none
- Note: Actors with zero scheduled days are included. Two different actors are named "Omar Adel" (ids 1 and 17).

| actor_rank | actor_id | full_name | shooting_days |
|---|---|---|---|
| 1 | 1 | Omar Adel | 7 |
| 2 | 2 | Sara Khaled | 6 |
| 3 | 3 | Ahmed Nabil | 4 |
| 4 | 4 | Mona Samir | 3 |
| 4 | 5 | Khaled Amin | 3 |
| 4 | 7 | Dina Ashraf | 3 |
| 4 | 14 | Rania Amr | 3 |
| 4 | 15 | Tarek Magdy | 3 |
| 5 | 9 | Habiba Hassan | 2 |
| 5 | 10 | Mohamed Tarek | 2 |
| 5 | 12 | Hana Wael | 2 |
| 5 | 13 | Mahmoud Fathy | 2 |
| 6 | 6 | Yara Mostafa | 1 |
| 6 | 8 | Youssef Ali | 1 |
| 6 | 11 | Karim Hany | 1 |
| 7 | 16 | Reserve Actor | 0 |
| 7 | 17 | Omar Adel | 0 |

## Q9 - Full call sheet for 2026-12-10
- Query source: `sql/q9_call_sheet.sql (M6)`
- Parameters: @shoot_date = 2026-12-10
- Note: Six result sets (Q9.1 .. Q9.6).

**Q9.1 header**

| shoot_date | call_time | wrap_time |
|---|---|---|
| 2026-12-10 | 06:00 | 18:00 |

**Q9.2 scenes**

| shoot_order | scene_number | part_no | heading | setting_type | time_of_day | location_name | permit_status |
|---|---|---|---|---|---|---|---|
| 1 | 1 | 1 | EXT. CAIRO TOWER - DAWN | EXT | DAWN | Cairo Tower Rooftop | VALID |
| 2 | 2 | 1 | EXT. CAIRO TOWER - DAY | EXT | DAY | Cairo Tower Rooftop | VALID |
| 3 | 3 | 1 | INT. INVESTIGATION OFFICE - DAY | INT | DAY | Studio Misr | VALID |

**Q9.3 cast**

| shoot_order | scene_number | character_name | version_label | actor_name | is_speaking | actor_availability |
|---|---|---|---|---|---|---|
| 2 | 2 | Adam | MAIN | Omar Adel | 1 | OK |
| 2 | 2 | Laila | MAIN | Sara Khaled | 1 | UNAVAILABLE |
| 3 | 3 | Adam | MAIN | Omar Adel | 1 | OK |
| 3 | 3 | Karim | MAIN | Ahmed Nabil | 1 | OK |
| 3 | 3 | Mariam | MAIN | Mona Samir | 0 | UNAVAILABLE |

**Q9.4 crew**

| shoot_order | scene_number | crew_member | role_name | crew_availability |
|---|---|---|---|---|
| 1 | 1 | Hossam Fahmy | DIRECTOR | OK |
| 1 | 1 | Nadia Kamel | DIRECTOR OF PHOTOGRAPHY | OK |
| 2 | 2 | Tamer Salah | CAMERA OPERATOR | UNAVAILABLE |
| 2 | 2 | Hossam Fahmy | DIRECTOR | OK |
| 2 | 2 | Nadia Kamel | DIRECTOR OF PHOTOGRAPHY | OK |
| 3 | 3 | Hossam Fahmy | DIRECTOR | OK |
| 3 | 3 | Yehia Sobhy | PRODUCTION ASSISTANT | OK |

**Q9.5 equipment**

| shoot_order | scene_number | asset_tag | equipment_name | equipment_category |
|---|---|---|---|---|
| 1 | 1 | CAM-A01 | ARRI Alexa Mini A | CAMERA |
| 1 | 1 | LGT-01 | LED Panel Kit | LIGHTING |
| 2 | 2 | LGT-01 | LED Panel Kit | LIGHTING |
| 2 | 2 | VEH-02 | Generator Van | VEHICLE |
| 3 | 3 | CAM-B01 | RED Komodo B | CAMERA |
| 3 | 3 | VEH-02 | Generator Van | VEHICLE |

**Q9.6 props and costumes**

| shoot_order | scene_number | item_name | item_type | state_note |
|---|---|---|---|---|
| 1 | 1 | Jacket | COSTUME | Clean |
| 1 | 1 | Glass | PROP | Full |
| 1 | 1 | Wristwatch | PROP | Intact, on left wrist |
| 2 | 2 | Dark suit | COSTUME | Pressed |
| 2 | 2 | Glass | PROP | Half empty |
| 3 | 3 | Case file | PROP | Sealed |
| 3 | 3 | Phone | PROP | Screen on |
