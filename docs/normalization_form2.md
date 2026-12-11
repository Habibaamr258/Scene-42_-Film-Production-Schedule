# Scene 42 — Normalization Form 2: Scene Breakdown Sheet (UNF → 3NF)

**Member 5.** The form below is an **Illustrative raw form** made by the team from the project's sample data (scene 6). It is not a client document.

**Assumptions:** a breakdown sheet carries character numbers, actor numbers and item numbers (standard on real breakdown sheets), because names are not unique (two actors are called "Omar Adel", two different glasses are both called "Glass").

---

## 0. The raw form

```
SCENE BREAKDOWN              Script: (title, version)       Scene: 6
Heading: INT. MAADI VILLA - DAY     Setting: INT     Time: DAY     Est. length: 4 min

Cast:   #1 Adam   - actor #1 Omar Adel   (MAIN)  speaking
        #4 Mariam - actor #4 Mona Samir  (MAIN)  speaking
        #7 Salma  - actor #7 Dina Ashraf (MAIN)  speaking

Props / Costumes:
        #1  Wristwatch (PROP)     state: Stopped at 3:15
        #3  Jacket     (COSTUME)  state: Torn sleeve, muddy
        #15 Wedding ring (PROP)   state: On finger
```

Problems: the script title is repeated on every sheet; "Wristwatch (PROP)" is rewritten on every scene where it appears; an actor's name is repeated for every scene. Rename an actor and many sheets change (update anomaly); an item cannot be stored before it appears in a scene (insert anomaly); removing the only scene that uses an item loses the item (delete anomaly).

## 1. UNF

```
SCENE_BREAKDOWN( script_title, script_version, scene_number, heading, setting_type,
                 time_of_day, estimated_length_minutes,
   { character_no, character_name, actor_no, actor_name, version_label, is_speaking },
   { item_no, item_name, item_type, state_note } )
```

## 2. UNF → 1NF

Cast list and item list are two independent repeating groups: each becomes its own relation and carries the scene key.

| Relation (1NF) | Attributes | Candidate key |
|---|---|---|
| R1 SCENE_SHEET | script_title, script_version, scene_number, heading, setting_type, time_of_day, estimated_length_minutes | (script_title, script_version, scene_number) |
| R2 SCENE_CAST | script_title, script_version, scene_number, character_no, character_name, actor_no, actor_name, version_label, is_speaking | (script_title, script_version, scene_number, character_no, actor_no, version_label) |
| R3 SCENE_ITEM | script_title, script_version, scene_number, item_no, item_name, item_type, state_note | (script_title, script_version, scene_number, item_no) |

**Functional dependencies:**
- FD1 `(script_title, script_version, scene_number) → heading, setting_type, time_of_day, estimated_length_minutes`
- FD2 `character_no → character_name`
- FD3 `actor_no → actor_name`
- FD4 `(script_title, script_version, scene_number, character_no, actor_no, version_label) → is_speaking`
- FD5 `item_no → item_name, item_type`
- FD6 `(script_title, script_version, scene_number, item_no) → state_note`

Not assumed: `character_no → actor_no` (young/old versions, doubles), `actor_name → actor_no` (duplicate names), `item_name → item_no` (two glasses).

## 3. 1NF → 2NF

**Rule:** no non-key attribute depends on only part of a candidate key.

- R2: FD2 depends on `character_no` only; FD3 on `actor_no` only. Both are partial dependencies.
- R3: FD5 depends on `item_no` only. Partial dependency.
- R1: FD1 uses the whole key. Already 2NF.

Result:

| Relation (2NF) | Attributes | Key |
|---|---|---|
| SCENE_SHEET | script_title, script_version, scene_number, heading, setting_type, time_of_day, estimated_length_minutes | (script_title, script_version, scene_number) |
| CHARACTER | character_no, character_name | character_no |
| ACTOR | actor_no, actor_name | actor_no |
| SCENE_CAST | script_title, script_version, scene_number, character_no, actor_no, version_label, is_speaking | (script_title, script_version, scene_number, character_no, actor_no, version_label) |
| ITEM | item_no, item_name, item_type | item_no |
| SCENE_ITEM_USE | script_title, script_version, scene_number, item_no, state_note | (script_title, script_version, scene_number, item_no) |

**Lossless:** every split joins back on `character_no`, `actor_no` or `item_no`. **Dependencies preserved:** FD2, FD3, FD5 each sit in one relation.

## 4. 2NF → 3NF

**Rule:** for every non-trivial FD `X → A`, X is a superkey or A is a prime attribute.

Check each relation:
- SCENE_SHEET: only FD1, whose left side is the key. 3NF.
- CHARACTER, ACTOR, ITEM: one FD each from the key. 3NF.
- SCENE_ITEM_USE: `state_note` depends on the whole key (scene, item). 3NF. The state note stays here and **not in ITEM**, because the same item has different states in different scenes (Wristwatch: intact in scene 1, cracked in scene 4).
- SCENE_CAST: only FD4. 3NF.

**Design decisions that are not forced by an FD** (be honest about this in the discussion):
1. The pair `(script_title, script_version)` is replaced by `script_id` in a `script` table. Its only attributes are the title and version, so the table is the key itself with a surrogate.
2. The triple `(character_no, actor_no, version_label)` is stored once as `cast_assignment` and scenes point to it with `cast_assignment_id`. This removes repetition and models "who plays which character" separately from "who is in which scene". It is not a 3NF violation that forces it.
3. Characters belong to a script (`character.script_id`).

Result (3NF):

| Relation | Attributes | Keys |
|---|---|---|
| SCRIPT | script_id, title, version_label | script_id ; (title, version_label) |
| SCENE | scene_id, script_id, scene_number, heading, setting_type, time_of_day, estimated_length_minutes | scene_id ; (script_id, scene_number) |
| CHARACTER | character_id, script_id, character_name | character_id ; (script_id, character_name) |
| ACTOR | actor_id, full_name | actor_id |
| CAST_ASSIGNMENT | cast_assignment_id, character_id, actor_id, version_label | cast_assignment_id ; (character_id, actor_id, version_label) |
| SCENE_CHARACTER | scene_id, cast_assignment_id, is_speaking | (scene_id, cast_assignment_id) |
| ITEM | item_id, item_name, item_type | item_id |
| SCENE_ITEM_USE | scene_id, item_id, state_note | (scene_id, item_id) |

These are exactly the tables `script`, `scene`, `character`, `actor`, `cast_assignment`, `scene_character` (Member 2) and `item`, `scene_item_use` (Member 5) in `scene42`.

## 5. Questions you must be able to answer

- **Which FD forced a split?** FD5 `item_no → item_name, item_type` took ITEM out of SCENE_ITEM; FD2 and FD3 took CHARACTER and ACTOR out of SCENE_CAST.
- **Why is `state_note` in SCENE_ITEM_USE and not in ITEM?** It depends on both the scene and the item (composite key), not on the item alone.
- **What does the composite key mean?** `(scene_id, item_id)` means one state note per item per scene (business rule BR-09).
- **What if the client wants a state per shooting part?** The grain changes to `(scene_id, part_no, item_id)` or to `schedule_id`; the key and Q3 change. Needs team agreement.
