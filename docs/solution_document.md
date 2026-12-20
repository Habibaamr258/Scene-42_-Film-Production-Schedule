# Solution Document — Scene 42: A Film Production Schedule

- **Project:** Idea 9 — Scene 42: A Film Production Schedule
- **Repository:** `Habibaamr258/Scene-42_-Film-Production-Schedule`
- **Owner:** Member 1 (Project Lead & Solution Document)
- **Database:** Microsoft SQL Server (`scene42` schema — 21 tables in 3NF)

---

## 1. Business Problem in Our Own Words

A film producer must schedule **120 scenes across 40 shooting days** while filming out of sequence. The production coordinates four tightly coupled domains:
1. **Script & Cast (`M2`):** Scripts, scenes, characters (speaking or silent), actors, and many-to-many casting (`cast_assignment`) supporting double roles, young/old versions, and stunt doubles.
2. **Locations, Permits & Schedule (`M3`):** Filming locations, time-bounded permits (`valid_from`..`valid_to`), inter-location travel times, shooting days, daily call sheets, and multi-day/reshot scenes (`part_no`).
3. **Crew, Equipment & Availability (`M4`):** Crew roles, crew members, equipment/vehicles (no double-booking on the same day), and actor/crew unavailability windows.
4. **Continuity (`M5`):** Props and costumes tracked across scenes shot on different days with per-scene `state_note` values (e.g., `"broken glass"`).

---

## 2. Client Interview & Design Decisions

- **Client Interview (12 Questions & Assumptions):** [docs/client_interview.pdf](client_interview.pdf)
- **Design Decisions & Business Rules Matrix:** [docs/design_decisions.pdf](design_decisions.pdf) *(Note on BR-07: final SQL enforces `UNIQUE(equipment_id, schedule_id)` per scene part in `equipment_booking`, while `Q6` detects and classifies same-day multi-scene equipment/crew usage.)*
- **Module-Specific Decisions:** [docs/decisions_script_cast.md](decisions_script_cast.md) (M2), [docs/decisions_crew_equipment.md](decisions_crew_equipment.md) (M4)

---

## 3. Entity Definitions & Two-Sentence Relationships

Detailed entity definitions (instance criteria and identifiers) and two-sentence relationships (`must/may`, `one/one or more`) are maintained per area and unified in the merged model:

- **Script & Cast (M2):** [docs/definitions_script_cast.md](definitions_script_cast.md) (`script`, `scene`, `character`, `actor`, `cast_assignment`, `scene_character`)
- **Locations, Permits & Schedule (M3):** [docs/definitions_locations_schedule.md](definitions_locations_schedule.md) (`location`, `permit`, `location_travel`, `shooting_day`, `call_sheet`, `scene_schedule`)
- **Crew, Equipment & Availability (M4):** [docs/definitions_crew_equipment.md](definitions_crew_equipment.md) (`crew_role`, `crew_member`, `crew_assignment`, `equipment`, `equipment_booking`, `actor_availability`, `crew_availability`)
- **Continuity (M5):** [docs/definitions_continuity.md](definitions_continuity.md) (`item`, `scene_item_use`)

### Core Cross-Domain Relationships (Two-Sentence Summary)
1. **Script – Scene:** Each `script` *must* contain *one or more* `scene`s. Each `scene` *must* belong to *exactly one* `script`.
2. **Actor – Character (`cast_assignment`):** Each `actor` *may* play *one or more* `character`s. Each `character` *must* be played by *one or more* `actor`s.
3. **Scene – ShootingDay (`scene_schedule`):** Each `scene` *may* be scheduled on *one or more* `shooting_day`s (via `part_no`). Each `shooting_day` *may* host *one or more* `scene`s.
4. **Location – Permit:** Each `location` *may* hold *one or more* `permit`s over time. Each `permit` *must* belong to *exactly one* `location`.
5. **Scene – Item (`scene_item_use`):** Each `scene` *may* use *one or more* continuity `item`s. Each `item` *may* appear in *one or more* `scene`s with a distinct `state_note`.

---

## 4. Conceptual E-R, Logical Model (3NF) & Normalization

- **Conceptual E-R Diagram:** [er/conceptual_er_reference.png](../er/conceptual_er_reference.png)
- **Logical Model (3NF, PK/FK marked):** [er/logical_model.md](../er/logical_model.md)
- **Normalization (Unnormalized → 3NF):**
  - Form 1 (Call Sheet): [docs/normalization_form1.md](normalization_form1.md)
  - Form 2 (Scene Breakdown): [docs/normalization_form2.md](normalization_form2.md)
  - Additional area checks: [docs/normalization_script_cast.md](normalization_script_cast.md), [docs/normalization_crew_equipment.md](normalization_crew_equipment.md)

---

## 5. Query Verification (Q1–Q9 Against Business Story)

| Query | Business Question | Owner | Saved Output |
| :--- | :--- | :--- | :--- |
| **Q1** | Scenes that need actor A on day D | M2 | `outputs/actual_Q1_Q8_cast.txt` |
| **Q2** | Days on which the permit of location L has expired | M3 | `outputs/actual_Q2_Q5_Q7_locations.txt` |
| **Q3** | Props used in scenes shot on different days (continuity) | M5 | `outputs/actual_Q3_continuity.txt` |
| **Q4** | If actor A is unavailable for two days, which scenes can still be shot | M4 | `outputs/actual_Q4_Q6_crew_equipment.txt` |
| **Q5** | Scenes not yet scheduled on any shooting day | M3 | `outputs/actual_Q2_Q5_Q7_locations.txt` |
| **Q6** | Double bookings: crew or equipment on two scenes on the same day | M4 | `outputs/actual_Q4_Q6_crew_equipment.txt` |
| **Q7** | Number of scenes per location and per shooting day | M3 | `outputs/actual_Q2_Q5_Q7_locations.txt` |
| **Q8** | Cast list per scene; actors with the most scheduled days | M2 | `outputs/actual_Q1_Q8_cast.txt` |
| **Q9** | Full call sheet for day D (scenes, actors, location, crew, equipment) | M6 | `outputs/actual_Q9_call_sheet.txt` |

---

## 6. Supporting Deliverables & Bonus

- **Problems Faced Log (5 Problems):** [docs/problems_log.md](problems_log.md)
- **Change-Request Drill (5 Rules):** [docs/change_request_drill.md](change_request_drill.md)
- **Citations:** [docs/citations.md](citations.md)
- **Bonus System Architecture & Design (5 Marks):** [docs/bonus_system_design.pdf](bonus_system_design.pdf)
