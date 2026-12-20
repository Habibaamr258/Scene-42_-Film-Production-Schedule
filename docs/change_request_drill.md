# Change-Request Drill — Scene 42

- **Owner:** Member 1 (with whole team in defense rehearsal)
- **Rule:** When a new business rule arrives, the team states **which entity classes, relationships, tables, and queries change** *before touching the database*.

| # | New Business Rule | Entities & Relationships Affected | Tables & Constraints Changed | Queries Affected | Owner |
| :- | :--- | :--- | :--- | :--- | :- |
| **CR-01** | **A scene may be shot across two days.** | `Scene` to `SceneSchedule` is `1:N`. | `scene_schedule` includes `part_no` in its unique key (`UNIQUE(scene_id, part_no)`). | `Q5` and `Q7` use `DISTINCT scene_id` / part handling. | M3 |
| **CR-02** | **One permit can cover several locations.** | `Permit` to `Location` changes from `1:N` to `M:N`. | Remove `location_id` FK from `permit`; add associative table `permit_location(permit_id, location_id)`. | `Q2` joins through `permit_location`. | M3 |
| **CR-03** | **An actor can have a stunt double.** | `cast_assignment` gains a role type or links to a `double` entity. | Add `cast_type` (`main`, `double`) to `cast_assignment` (already supported via `version_label`). | `Q1` and `Q8` filter or display `version_label`. | M2 |
| **CR-04** | **Crew availability is by shift (morning, night).** | `crew_availability` and `crew_assignment` gain a `Shift` dimension. | Add `shift` (`morning`, `night`) column or `shift` lookup table; include `shift` in uniqueness checks. | `Q4` and `Q6` filter/group by `shift` as well as `day_id`. | M4 |
| **CR-05** | **A prop is rented from a vendor with a return date.** | Add new entity `Vendor`; `Vendor` `1:N` `item`. | Create `vendor(vendor_id, name, contact)`; add `vendor_id` FK and `return_date` to `item`. | `Q3` (continuity across days) is **unaffected**. | M5 |
