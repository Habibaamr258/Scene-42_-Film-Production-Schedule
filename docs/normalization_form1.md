# Scene 42 — Normalization Form 1: Call Sheet (UNF → 3NF)

**Member 5.** The form below is an **Illustrative raw form** made by the team from the project's sample data (day 2026-12-11). It is not a client document.

**Assumptions for this form:** one script only; scene numbers are unique inside that script; the sheet shows names, but names are not trusted as identifiers (two crew members are called "Mohamed Ali", two actors "Omar Adel").

---

## 0. The raw form

```
CALL SHEET                         Date: 2026-12-11   Call: 07:00   Wrap: 19:00

Scene 4  "INT. INTERVIEW ROOM - DAY"   Part 1   Order 1   Studio Misr, Al Haram St, Giza
  Cast:      Laila - Sara Khaled | Karim - Ahmed Nabil | Hassan - Khaled Amin
  Crew:      Rana Mahdy - SOUND MIXER | Walid Zaki - BOOM OPERATOR
  Equipment: CAM-A01 ARRI Alexa Mini A (CAMERA) | SND-01 Sound Kit A (SOUND)

Scene 5  "INT. ARCHIVE ROOM - NIGHT"   Part 1   Order 2   Studio Misr, Al Haram St, Giza
  Cast:      Karim - Ahmed Nabil (silent) | Nour - Yara Mostafa
  Crew:      Rana Mahdy - SOUND MIXER
  Equipment: CAM-A01 ARRI Alexa Mini A (CAMERA) | SND-01 Sound Kit A (SOUND)
```

Problems of this form: "Studio Misr" and its address, the scene heading, the camera name and Rana's role are written again and again. Change the address of Studio Misr and you must edit every line (update anomaly). A new equipment item cannot be stored until it is on some sheet (insert anomaly). Delete the last sheet that uses CAM-A01 and the camera disappears (delete anomaly).

## 1. UNF

```
CALL_SHEET( shoot_date, call_time, wrap_time,
   { scene_number, heading, part_no, shoot_order, location_name, location_address,
       { character_name, actor_no, actor_name, is_speaking },
       { crew_name, role_name },
       { asset_tag, equipment_name, equipment_category } } )
```

`{ }` = repeating group. Groups inside the scene are independent of each other.

## 2. UNF → 1NF

**Rule:** every value atomic, no repeating groups. Each group becomes its own relation and carries the key of its parent. I do not merge cast × crew × equipment in one flat relation: they are independent, so a flat one would hold 3 × 2 × 2 = 12 rows for scene 4 only, with every fact repeated.

| Relation (1NF) | Attributes | Candidate keys |
|---|---|---|
| R1 DAY | shoot_date, call_time, wrap_time | shoot_date |
| R2 SCENE_PART | shoot_date, scene_number, part_no, shoot_order, heading, location_name, location_address | (scene_number, part_no) ; (shoot_date, shoot_order) |
| R3 PART_CAST | scene_number, part_no, character_name, actor_no, actor_name, is_speaking | (scene_number, part_no, character_name, actor_no) |
| R4 PART_CREW | scene_number, part_no, crew_no, crew_name, role_name | (scene_number, part_no, crew_no, role_name) |
| R5 PART_EQUIPMENT | scene_number, part_no, asset_tag, equipment_name, equipment_category | (scene_number, part_no, asset_tag) |

`crew_no` and `actor_no` (a number on the form) are added where names repeat. The raw form must carry them, because names are not unique.

**Functional dependencies found (from the real tables):**
- FD1 `shoot_date → call_time, wrap_time`
- FD2 `(scene_number, part_no) → shoot_date, shoot_order, location_name`
- FD3 `(shoot_date, shoot_order) → scene_number, part_no`
- FD4 `scene_number → heading`
- FD5 `location_name → location_address` (assumption of this form; in the database a location is identified by `location_id`)
- FD6 `asset_tag → equipment_name, equipment_category`
- FD7 `crew_no → crew_name`
- FD9 `actor_no → actor_name`
- FD8 `(scene_number, part_no, crew_no) → role_name` is **not** assumed: the same person can hold two roles on one part (key keeps `role_name`).

Not assumed: `scene_number → shoot_date` (a scene can be shot on two days), `character_name → actor_name` (doubles, young/old).

## 3. 1NF → 2NF

**Rule:** no non-key attribute depends on only part of a candidate key.

Partial dependencies:
- R2: FD4 `scene_number → heading` — `heading` depends on part of the key `(scene_number, part_no)`.
- R3: `is_speaking` depends on `(scene_number, character_name, actor_no)`, not on `part_no` (cast is per scene, not per part).
- R3: FD9 `actor_no → actor_name` — part of the key.
- R4: FD7 `crew_no → crew_name` — part of the key.
- R5: FD6 `asset_tag → equipment_name, equipment_category` — part of the key.

Result:

| Relation (2NF) | Attributes | Key |
|---|---|---|
| DAY | shoot_date, call_time, wrap_time | shoot_date |
| SCENE | scene_number, heading | scene_number |
| SCHEDULE | scene_number, part_no, shoot_date, shoot_order, location_name, location_address | (scene_number, part_no) ; (shoot_date, shoot_order) |
| SCENE_CAST | scene_number, character_name, actor_no, is_speaking | (scene_number, character_name, actor_no) |
| ACTOR | actor_no, actor_name | actor_no |
| CREW | crew_no, crew_name | crew_no |
| CREW_ASSIGNMENT | scene_number, part_no, crew_no, role_name | (scene_number, part_no, crew_no, role_name) |
| EQUIPMENT | asset_tag, equipment_name, equipment_category | asset_tag |
| EQUIPMENT_BOOKING | scene_number, part_no, asset_tag | all three |

**Why:** heading, actor name, crew name and camera name are now stored once. **Lossless:** each split joins back on the key that was shared (scene_number, crew_no, asset_tag). **Dependencies:** FD4, FD6, FD7, FD9 each sit in one relation.

## 4. 2NF → 3NF

**Rule:** for every non-trivial FD `X → A`, X is a superkey or A is a prime attribute.

Violation: in SCHEDULE, FD5 `location_name → location_address`. `location_name` is not a key of SCHEDULE and `location_address` is not prime (transitive dependency through the key).

Also: `role_name` is a free text repeated for every assignment; `crew_role` is its own entity (FD `crew_role_id ↔ role_name`).

Result (3NF):

| Relation | Attributes | Keys |
|---|---|---|
| DAY / `shooting_day` + `call_sheet` | shoot_date, call_time, wrap_time | shoot_date |
| SCENE | scene_number, heading | scene_number |
| LOCATION | location_name, location_address | location_name |
| SCHEDULE | scene_number, part_no, shoot_date, shoot_order, location_name | (scene_number, part_no) ; (shoot_date, shoot_order) |
| SCENE_CAST | scene_number, character_name, actor_no, is_speaking | (scene_number, character_name, actor_no) |
| ACTOR | actor_no, actor_name | actor_no |
| CREW | crew_no, crew_name | crew_no |
| CREW_ROLE | role_name | role_name |
| CREW_ASSIGNMENT | scene_number, part_no, crew_no, role_name | whole row |
| EQUIPMENT | asset_tag, equipment_name, equipment_category | asset_tag |
| EQUIPMENT_BOOKING | scene_number, part_no, asset_tag | whole row |

**3NF check for SCHEDULE:** the only FDs are from its two candidate keys, so every determinant is a superkey. `shoot_date` is prime (it is in the key `(shoot_date, shoot_order)`), so FD1 lives in DAY without causing a problem here.

**Lossless:** LOCATION ⋈ SCHEDULE on `location_name` returns the old SCHEDULE. **Dependency-preserving:** FD5 is now inside LOCATION.

## 5. Mapping to the real database

| 3NF relation here | Table in `scene42` | Change |
|---|---|---|
| DAY | `shooting_day`, `call_sheet` | `shoot_date` → `day_id`; times stored in `call_sheet` (1:1 with day) |
| SCENE | `scene` | `scene_number` → `scene_id` (+ `script_id`) |
| LOCATION | `location` | name → `location_id` (name is not unique in the database) |
| SCHEDULE | `scene_schedule` | `schedule_id` as key; `(scene_id, part_no)` and `(day_id, shoot_order)` are unique |
| SCENE_CAST | `scene_character` + `cast_assignment` | pair (character, actor) → `cast_assignment_id` |
| ACTOR | `actor` | |
| CREW | `crew_member` | |
| CREW_ROLE | `crew_role` | |
| CREW_ASSIGNMENT | `crew_assignment` | keyed by `schedule_id`, not by scene |
| EQUIPMENT | `equipment` | |
| EQUIPMENT_BOOKING | `equipment_booking` | keyed by `schedule_id` |

Surrogate ids (`..._id`) replace natural keys. This is a design choice, not a normal-form requirement.

## 6. Questions you must be able to answer

- **Which FD forced a split?** FD4 (`scene_number → heading`) forced SCENE out of SCENE_PART; FD5 (`location_name → location_address`) forced LOCATION out of SCHEDULE.
- **Why not one flat table?** Cast, crew and equipment are independent lists of the same scene part; one table would multiply them.
- **Why is crew attached to the scene part and not to the scene?** A scene shot over two days has two schedule rows; the crew can differ between them.
