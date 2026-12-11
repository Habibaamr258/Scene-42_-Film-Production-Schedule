# Scene 42 — Continuity

## Member 5 — Entity and Relationship Definitions

**Project:** Scene 42 — Film Production Schedule
**DBMS:** Microsoft SQL Server 2022
**Schema:** `scene42`
**Design Status:** Proposed design (DD-07 / BR-09); pending team approval. Not yet executed on SQL Server.

---

## 1. Entity Definitions

### 1.1 Item

**Definition:** An item is one distinct physical prop or costume piece that must look the same between scenes.

**What makes something an instance:** A prop or costume piece used in the film (for example a wristwatch or a jacket).

**What makes one instance different from another:** Each item has a unique `item_id`. Two items may share a name (two different glasses), so the name is not unique.

### 1.2 SceneItemUse

**Definition:** A scene item use records that one item appears in one scene, with the state of the item in that scene.

**What makes something an instance:** An item appearing in a scene.

**What makes one instance different from another:** The pair `(scene_id, item_id)` is unique. There is one `state_note` per item per scene.

## 2. Relationships (two-sentence form)

**Scene — SceneItemUse**
- Each scene may have one or more item-use records.
- Each item-use record must belong to exactly one scene.

**Item — SceneItemUse**
- Each item may have one or more scene-use records.
- Each scene-use record must refer to exactly one item.

("May have one or more" includes zero.)

## 3. Tables

| Table | Key | Columns |
|---|---|---|
| `item` | PK `item_id` | `item_name`, `item_type` (PROP / COSTUME) |
| `scene_item_use` | PK `(scene_id, item_id)`; FK `scene_id` → `scene`; FK `item_id` → `item` | `state_note` (optional) |

## 4. Link to the other members' work

- `scene_item_use.scene_id` → `scene42.scene` (Member 2).
- Days of an item come through `scene_schedule.scene_id` → `shooting_day` (Member 3), so Q3 needs no extra table.
- A scene shot over two days (part 1, part 2) counts both days in Q3.

## 5. Assumptions (need approval)

1. `state_note` is optional.
2. An item is required in every part of the scene it is linked to (same state for all parts).
3. An item is one physical piece, not a type of piece.
4. Costumes are in the same table as props (`item_type`), not a separate table.

## 6. Rejected alternatives

- Separate `prop` and `costume` tables: duplicated structure, two link tables.
- `continuity_note` as a third table: no independent meaning, state already lives in `scene_item_use` (DD-07).
- State per shooting part: changes the grain, needs team agreement.

## 7. Business rule

An item has one state note per scene — enforced by the composite primary key `(scene_id, item_id)`.

## 8. Change request: prop rented from a vendor with a return date

New entity `vendor`; `item` gets `vendor_id` (FK, nullable) and `return_date`. Q3 is unchanged.
