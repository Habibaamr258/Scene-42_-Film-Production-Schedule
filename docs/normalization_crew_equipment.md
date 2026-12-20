# Scene 42 — Member 4 Logical Model and Normalization

## 1. Relational mapping

PK = primary key; AK = alternate candidate key; FK = foreign key. All relations are in schema scene42.

| Relation (attributes in DDL order) | PK | AK | FK targets |
|---|---|---|---|
| crew_role(crew_role_id, role_name) | crew_role_id | role_name | — |
| crew_member(crew_member_id, full_name) | crew_member_id | — | — |
| crew_assignment(crew_assignment_id, crew_member_id, schedule_id, crew_role_id) | crew_assignment_id | (crew_member_id, schedule_id, crew_role_id) | crew_member, scene_schedule, crew_role |
| equipment(equipment_id, asset_tag, equipment_name, equipment_category) | equipment_id | asset_tag | — |
| equipment_booking(equipment_booking_id, equipment_id, schedule_id) | equipment_booking_id | (equipment_id, schedule_id) | equipment, scene_schedule |
| actor_availability(actor_availability_id, actor_id, unavailable_from, unavailable_to, reason) | actor_availability_id | (actor_id, unavailable_from, unavailable_to) | actor |
| crew_availability(crew_availability_id, crew_member_id, unavailable_from, unavailable_to, reason) | crew_availability_id | (crew_member_id, unavailable_from, unavailable_to) | crew_member |

## 2. Functional dependencies

Under documented business semantics, each candidate key determines every attribute in its relation. Specifically:

- crew_role_id → role_name; role_name → crew_role_id.
- crew_member_id → full_name; full_name is not unique.
- crew_assignment_id → crew_member_id, schedule_id, crew_role_id; the three-column alternate key → crew_assignment_id. No member-to-role dependency is assumed.
- equipment_id → asset_tag, equipment_name, equipment_category; asset_tag → equipment_id, equipment_name, equipment_category. Equipment names need not uniquely determine category or asset identity.
- equipment_booking_id → equipment_id, schedule_id; (equipment_id, schedule_id) → equipment_booking_id.
- actor_availability_id → actor_id, unavailable_from, unavailable_to, reason; (actor_id, unavailable_from, unavailable_to) → actor_availability_id, reason.
- crew_availability_id → crew_member_id, unavailable_from, unavailable_to, reason; (crew_member_id, unavailable_from, unavailable_to) → crew_availability_id, reason.

Upstream schedule_id determines day_id, location_id, scene_id and part_no; day_id determines shoot_date. These are deliberately not stored again in assignment or booking.

## 3. Illustrative raw form A — crew allocation

This is a constructed teaching example, not an original client form.

UNF: CrewAllocation(schedule_id, shoot_date, {crew_member_id, full_name, {crew_role_id, role_name}}). Repeating groups are not atomic.

1NF: AllocationFlat(schedule_id, shoot_date, crew_member_id, full_name, crew_role_id, role_name). Candidate key (schedule_id, crew_member_id, crew_role_id). Example: (1, 2026-12-10, 1, Hossam Fahmy, 1, DIRECTOR).

2NF: Separate member name, role label and schedule facts because they depend on proper subsets of the key. Keep allocation(schedule_id, crew_member_id, crew_role_id), crew_member(crew_member_id, full_name), crew_role(crew_role_id, role_name), and schedule facts.

3NF: Resolve schedule facts through existing scene_schedule and shooting_day: schedule_id → day_id → shoot_date. Do not copy shoot_date into allocation. Introduce crew_assignment_id as a surrogate while preserving the original composite candidate key with UNIQUE. Role name remains in crew_role, not in crew_assignment.

Lossless: each separation joins on a key of the extracted relation (member, role, schedule or day). Original listed dependencies are preserved in their respective relations or existing schedule relations. Surrogate ID does not change the business grain.

## 4. Illustrative raw form B — equipment allocation and absence register

Constructed teaching example, not a client-supplied form.

UNF equipment form: ScheduleAssets(schedule_id, day_id, shoot_date, {equipment_id, asset_tag, equipment_name, equipment_category}).

1NF: AssetUseFlat(schedule_id, day_id, shoot_date, equipment_id, asset_tag, equipment_name, equipment_category), with candidate key (schedule_id, equipment_id); (schedule_id, asset_tag) is also a candidate key assuming unique asset tags.

2NF: separate equipment descriptions and schedule facts from booking because they depend on proper subsets of candidate keys. Keep equipment and the association of equipment with schedule.

3NF: retain day and date in upstream schedule/day relations, eliminating schedule_id → day_id → shoot_date from the booking. Add equipment_booking_id and preserve UNIQUE(equipment_id, schedule_id). Equipment keeps its unique asset tag. Decomposition is lossless via equipment and schedule/day keys, with the stated dependencies preserved.

Absence register (supplementary): PersonAbsence(person_type, person_id, full_name, {from_date, to_date, reason}). Flatten intervals; key (person_type, person_id, from_date, to_date). Remove full_name as dependent on person identity only. Use separate actor_availability and crew_availability relations referencing actual person tables. Splitting by type is a referential-integrity choice, not a requirement of 3NF. The original typed absence rows can be reconstructed by UNION ALL with a type discriminator and join to the appropriate person table; no assumption that actor and crew IDs share a namespace.

## 5. Normal form assessment

All seven relations have atomic attributes (1NF). Non-key attributes depend on whole candidate keys, including composite alternate keys (2NF). No documented non-key determinant creates a transitive dependency (3NF). Under the stated FD set, every nontrivial determinant is a superkey (BCNF). This conclusion depends on business assumptions, including role per assignment and individually identified equipment. It is not established merely by using surrogate IDs.

The reason for an unavailable interval depends on the entire period key; overlapping distinct periods do not violate normalization. Exact duplicate intervals are rejected. Availability and resource conflicts are cross-row business rules, not normalization defects.

## 6. Verification and limitations

Seven tables and seven FKs were created successfully; 130 synthetic Member 4 rows loaded. On 11 December 2026 all 28 numbered tests passed on SQL Server 2022, engine 16.0.1230.4. Q4 and Q6 returned 20 and 15 rows; validation returned 14 actor-part, 12 crew-part and 8 equipment-day findings. Final team approval of booking grain, role multiplicity and BR-07 remains pending. GLM independent review and full-project integration remain pending. Regression checks partly reproduce query logic, and rollback checks do not establish complete database equivalence. Final student-drawn ERD and mapping remain separate deliverables.
