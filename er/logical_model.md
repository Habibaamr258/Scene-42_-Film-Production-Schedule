# Scene 42 — Merged Logical Model (relational notation, 3NF)

**Member 5.** Built from the DDL files of Member 2 (`02_script_cast.sql`), Member 3 (`03_locations_schedule.sql`), Member 4 (`04_crew_equipment_availability.sql`) and Member 5 (`05_continuity.sql`).
**DBMS:** Microsoft SQL Server 2022, schema `scene42`. **Status:** proposed; every table must be confirmed by its owner. Total: **21 tables** (6 + 6 + 7 + 2).

Notation: <u>underline</u> = primary key (PK). FK = foreign key. AK = alternate (unique) key. `*` = nullable.

---

## 1. Tables

### Script & Cast (Member 2)

| Table | Columns | Keys |
|---|---|---|
| **script** | <u>script_id</u>, title, version_label | PK script_id; AK (title, version_label) |
| **scene** | <u>scene_id</u>, script_id, scene_number, heading, setting_type, time_of_day, estimated_length_minutes | PK scene_id; FK script_id → script; AK (script_id, scene_number) |
| **character** | <u>character_id</u>, script_id, character_name | PK character_id; FK script_id → script; AK (script_id, character_name) |
| **actor** | <u>actor_id</u>, full_name | PK actor_id |
| **cast_assignment** | <u>cast_assignment_id</u>, character_id, actor_id, version_label | PK cast_assignment_id; FK character_id → character; FK actor_id → actor; AK (character_id, actor_id, version_label) |
| **scene_character** | <u>scene_id</u>, <u>cast_assignment_id</u>, is_speaking | PK (scene_id, cast_assignment_id); FK scene_id → scene; FK cast_assignment_id → cast_assignment |

### Locations, Permits & Schedule (Member 3)

| Table | Columns | Keys |
|---|---|---|
| **location** | <u>location_id</u>, name, location_type, address, setting | PK location_id |
| **permit** | <u>permit_id</u>, location_id, issuing_authority, valid_from, valid_to | PK permit_id; FK location_id → location |
| **shooting_day** | <u>day_id</u>, shoot_date | PK day_id; AK shoot_date |
| **call_sheet** | <u>call_sheet_id</u>, day_id, call_time, wrap_time | PK call_sheet_id; FK day_id → shooting_day; AK day_id |
| **location_travel** | <u>travel_id</u>, from_location_id, to_location_id, travel_minutes | PK travel_id; FK from_location_id → location; FK to_location_id → location; AK (from_location_id, to_location_id) |
| **scene_schedule** | <u>schedule_id</u>, scene_id, day_id, location_id, part_no, shoot_order | PK schedule_id; FK scene_id → scene; FK day_id → shooting_day; FK location_id → location; AK (scene_id, part_no); AK (day_id, shoot_order) |

### Crew, Equipment & Availability (Member 4)

| Table | Columns | Keys |
|---|---|---|
| **crew_role** | <u>crew_role_id</u>, role_name | PK crew_role_id; AK role_name |
| **crew_member** | <u>crew_member_id</u>, full_name | PK crew_member_id |
| **equipment** | <u>equipment_id</u>, asset_tag, equipment_name, equipment_category | PK equipment_id; AK asset_tag |
| **crew_assignment** | <u>crew_assignment_id</u>, crew_member_id, schedule_id, crew_role_id | PK crew_assignment_id; FK crew_member_id → crew_member; FK schedule_id → scene_schedule; FK crew_role_id → crew_role; AK (crew_member_id, schedule_id, crew_role_id) |
| **equipment_booking** | <u>equipment_booking_id</u>, equipment_id, schedule_id | PK equipment_booking_id; FK equipment_id → equipment; FK schedule_id → scene_schedule; AK (equipment_id, schedule_id) |
| **actor_availability** | <u>actor_availability_id</u>, actor_id, unavailable_from, unavailable_to, reason* | PK actor_availability_id; FK actor_id → actor; AK (actor_id, unavailable_from, unavailable_to) |
| **crew_availability** | <u>crew_availability_id</u>, crew_member_id, unavailable_from, unavailable_to, reason* | PK crew_availability_id; FK crew_member_id → crew_member; AK (crew_member_id, unavailable_from, unavailable_to) |

### Continuity (Member 5)

| Table | Columns | Keys |
|---|---|---|
| **item** | <u>item_id</u>, item_name, item_type | PK item_id |
| **scene_item_use** | <u>scene_id</u>, <u>item_id</u>, state_note* | PK (scene_id, item_id); FK scene_id → scene; FK item_id → item |

---

## 2. Foreign keys at a glance

| Child table | Column | Parent table |
|---|---|---|
| scene | script_id | script |
| character | script_id | script |
| cast_assignment | character_id, actor_id | character, actor |
| scene_character | scene_id, cast_assignment_id | scene, cast_assignment |
| permit | location_id | location |
| call_sheet | day_id | shooting_day |
| location_travel | from_location_id, to_location_id | location, location |
| scene_schedule | scene_id, day_id, location_id | scene, shooting_day, location |
| crew_assignment | crew_member_id, schedule_id, crew_role_id | crew_member, scene_schedule, crew_role |
| equipment_booking | equipment_id, schedule_id | equipment, scene_schedule |
| actor_availability | actor_id | actor |
| crew_availability | crew_member_id | crew_member |
| scene_item_use | scene_id, item_id | scene, item |

The centre of the model is `scene` (and `scene_schedule` for resources). `scene_character` and `scene_item_use` connect to `scene`; `crew_assignment` and `equipment_booking` connect to `scene_schedule`, not to `scene`, because a scene shot over two days has two schedule rows.

## 3. Merge notes (overlaps and clashes)

- **scene** appears in the parts of M2, M3 and M5. It is defined once (Member 2); the others only reference `scene_id`.
- **actor** is defined by Member 2; Member 4 references it in `actor_availability`.
- **scene_schedule** is defined by Member 3; Member 4 references `schedule_id` in `crew_assignment` and `equipment_booking`.
- **shooting_day** is defined by Member 3. Member 5 does not duplicate it; Q3 reads days through `scene_schedule`.
- **Names:** all tables are singular snake_case. The key is `table_id`, except link tables with composite keys (`scene_character`, `scene_item_use`).
- **Availability** is stored as unavailable periods, one table for actors and one for crew (Member 4's decision).
- **location_travel** is directional: (A → B) and (B → A) are separate rows.
- No duplicate entity was found, and no name clash between tables.

## 4. 3NF audit (every table)

Test: for every non-trivial FD `X → A`, X is a superkey or A is a prime attribute. Only the FDs below are assumed; they come from the declared keys and constraints in the DDL.

| Table | Candidate keys | Non-key attributes depend on | 3NF |
|---|---|---|---|
| script | script_id; (title, version_label) | the keys only | Yes |
| scene | scene_id; (script_id, scene_number) | the keys only | Yes |
| character | character_id; (script_id, character_name) | the keys only | Yes |
| actor | actor_id | actor_id (full_name is not unique) | Yes |
| cast_assignment | cast_assignment_id; (character_id, actor_id, version_label) | all attributes are prime | Yes |
| scene_character | (scene_id, cast_assignment_id) | the whole key → is_speaking | Yes |
| location | location_id | location_id | Yes |
| permit | permit_id | permit_id | Yes |
| shooting_day | day_id; shoot_date | either key | Yes |
| call_sheet | call_sheet_id; day_id | either key | Yes |
| location_travel | travel_id; (from_location_id, to_location_id) | either key → travel_minutes | Yes |
| scene_schedule | schedule_id; (scene_id, part_no); (day_id, shoot_order) | any key → location_id | Yes |
| crew_role | crew_role_id; role_name | either key | Yes |
| crew_member | crew_member_id | crew_member_id | Yes |
| equipment | equipment_id; asset_tag | either key → name, category | Yes |
| crew_assignment | crew_assignment_id; (crew_member_id, schedule_id, crew_role_id) | all other attributes are prime | Yes |
| equipment_booking | equipment_booking_id; (equipment_id, schedule_id) | all other attributes are prime | Yes |
| actor_availability | actor_availability_id; (actor_id, unavailable_from, unavailable_to) | either key → reason | Yes |
| crew_availability | crew_availability_id; (crew_member_id, unavailable_from, unavailable_to) | either key → reason | Yes |
| item | item_id | item_id (item_name is not unique) | Yes |
| scene_item_use | (scene_id, item_id) | the whole key → state_note | Yes |

Notes:
- A surrogate key alone does not prove 3NF; the check above uses the keys and the dependencies among attributes.
- Not assumed: `scene_id → day_id` (a scene can be shot on two days), `character_id → actor_id` (doubles, young/old), `full_name → actor_id` or `crew_member_id` (duplicate names exist in the data), `location.address → name`.
- Under these FDs every determinant is also a candidate key, so the tables are in BCNF as well. This is **not claimed in general**: it depends on the FD list above, and the owners must confirm that no other dependency (for example between `location_type` and `setting`) exists.

## 5. Rules enforced by constraints and by queries (from the shared rules table)

| Rule | Where |
|---|---|
| Every scene belongs to exactly one script | NOT NULL FK `scene.script_id` |
| A permit ends on or after it starts | CHECK `valid_from <= valid_to` |
| Two shooting days cannot have the same date | UNIQUE `shoot_date` |
| Call time is before wrap time | CHECK in `call_sheet` |
| Equipment on one scene part at most | UNIQUE `(equipment_id, schedule_id)` |
| An item has one state note per scene | PK `(scene_id, item_id)` |
| Scene at a location with a valid permit | Query Q2 reports violations |
| Actor not scheduled when unavailable | Query Q4 |

## 6. Open points for the team

1. Final table count: 21 if the two-table continuity design is approved (DD-07).
2. `state_note` optional or required (Member 5 proposes optional).
3. Meaning of Q3 for an item in one scene shot on two days (Notebook).
4. Casting path and V1/V2 validation rules (pending decisions listed in the Member 5 guide).
