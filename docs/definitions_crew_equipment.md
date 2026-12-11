# Scene 42 — Member 4: Crew, Equipment & Availability

Implementation candidate for SQL Server 2022, schema `scene42`. Verified locally on 11 December 2026 (engine 16.0.1230.4). Team policy approval remains pending.

## 1. Entity definitions and grain

| Entity | Definition / one row represents | Sample rows |
|---|---|---:|
| crew_role | A named production job or responsibility. | 10 |
| crew_member | An individual crew member, identified independently of their name. | 15 |
| crew_assignment | One crew member performing one role on one scheduled scene part. | 30 |
| equipment | An individually tagged physical production asset, including vehicles. | 15 |
| equipment_booking | One asset reserved for one scheduled scene part. | 30 |
| actor_availability | One inclusive date interval during which an actor is unavailable. | 15 |
| crew_availability | One inclusive date interval during which a crew member is unavailable. | 15 |

Total: 130 synthetic records. The role lookup contains ten representative categories; the main crew and equipment tables contain fifteen rows each. Whether the instructor counts lookup tables as main tables must be confirmed.

## 2. Attribute dictionary

All IDs below are INT. Each table's own ID is an IDENTITY(1,1) primary key. All attributes are NOT NULL except availability reason.

| Table | Attribute | Type | Meaning / constraint |
|---|---|---|---|
| crew_role | crew_role_id | INT | PK |
| crew_role | role_name | NVARCHAR(60) | Unique, nonblank role label |
| crew_member | crew_member_id | INT | PK |
| crew_member | full_name | NVARCHAR(120) | Nonblank; duplicate names permitted |
| crew_assignment | crew_assignment_id | INT | PK |
| crew_assignment | crew_member_id | INT | FK to crew_member |
| crew_assignment | schedule_id | INT | FK to Member 3 scene_schedule |
| crew_assignment | crew_role_id | INT | FK to crew_role |
| equipment | equipment_id | INT | PK |
| equipment | asset_tag | VARCHAR(20) | Unique nonblank physical asset identifier |
| equipment | equipment_name | NVARCHAR(100) | Nonblank asset description |
| equipment | equipment_category | VARCHAR(10) | CAMERA, LIGHTING, SOUND, GRIP, VEHICLE, OTHER |
| equipment_booking | equipment_booking_id | INT | PK |
| equipment_booking | equipment_id | INT | FK to equipment |
| equipment_booking | schedule_id | INT | FK to scene_schedule |
| actor_availability | actor_availability_id | INT | PK |
| actor_availability | actor_id | INT | FK to Member 2 actor |
| actor_availability | unavailable_from | DATE | First unavailable date |
| actor_availability | unavailable_to | DATE | Last unavailable date, >= first date |
| actor_availability | reason | NVARCHAR(100) | Optional explanation |
| crew_availability | crew_availability_id | INT | PK |
| crew_availability | crew_member_id | INT | FK to crew_member |
| crew_availability | unavailable_from | DATE | First unavailable date |
| crew_availability | unavailable_to | DATE | Last unavailable date, >= first date |
| crew_availability | reason | NVARCHAR(100) | Optional explanation |

## 3. Relationship definitions

Each relationship is 1:N, with optional participation on the parent side (0..N) and mandatory participation on the child side (1..1).

1. **Crew member — performs — crew assignment.** A crew member may have one or more crew assignments. Each crew assignment must refer to one and only one crew member.
2. **Crew role — classifies — crew assignment.** A crew role may classify one or more crew assignments. Each crew assignment must specify one and only one crew role.
3. **Scene schedule — receives — crew assignment.** A scheduled scene part may receive one or more crew assignments. Each crew assignment must belong to one and only one scheduled scene part.
4. **Equipment — is reserved through — equipment booking.** An equipment asset may have one or more equipment bookings. Each equipment booking must refer to one and only one equipment asset.
5. **Scene schedule — requires — equipment booking.** A scheduled scene part may have one or more equipment bookings. Each equipment booking must belong to one and only one scheduled scene part.
6. **Actor — has — actor availability.** An actor may have one or more recorded unavailable periods. Each actor availability record must refer to one and only one actor.
7. **Crew member — has — crew availability.** A crew member may have one or more recorded unavailable periods. Each crew availability record must refer to one and only one crew member.

## 4. Business rules

- Exact duplicate assignments (member, schedule, role), bookings (equipment, schedule) and unavailable intervals (person, from, to) are rejected by UNIQUE constraints.
- Multiple roles for a crew member on one part are allowed. Names are not identifiers.
- Unavailable periods use inclusive dates; overlapping nonidentical periods are allowed. Absence of a record means no known unavailability, not confirmed availability.
- A booking references schedule_id; day and location are derived from scene_schedule rather than duplicated.
- Draft schedules may contain availability violations. V-ACT and V-CREW detect these rather than preventing them.
- BR-07 literal policy (one distinct scene per equipment per day) is detected by V-BR07, not enforced. Revised resource reuse policy requires team approval.
- No actual temporal overlap can be proven from shoot_order and dates alone. Recorded travel duration does not prove that sufficient time exists.
- Q4 uses a hypothetical actor/date window and does not read persisted availability. All selected casting assignments are required for every scheduled part under the current Member 2 assumption.

## 5. Queries and verification

Q4 returned 20 scene classifications: 9 scheduled scenes not requiring actor 1, 6 requiring the actor but outside the window, 1 partially blocked multi-part scene, 3 unscheduled candidates, 1 unscheduled scene requiring the actor. For 17–18 December 2026 only scene 16 is already scheduled and unaffected by that actor's absence; scenes 15, 18 and 20 are unscheduled candidates. This does not guarantee full shooting feasibility.

Q6 returned 15 resource-day findings (7 crew, 8 equipment); 8 same-location and 7 multi-location with travel records. V-ACT returned 14, V-CREW 12 and V-BR07 8 expected draft findings. These are not necessarily distinct real-world conflicts.

All 28 numbered Member 4 tests passed on Scene42_M4_Test on 11 December 2026. Evidence: `results/member-4/`. Regression probes partly reproduce query logic; rollback checks counts and the travel fixture, not complete database equivalence. Identity counters may advance on rollback. GLM review and DDL failure testing remain pending.

## 6. Integration and references

Creation order: skeleton, Member 2 DDL, Member 3 DDL, Member 4 DDL. Load Member 2 and Member 3 fixtures before Member 4. Member 4 loader requires empty target tables and the expected upstream schedule identifiers/dates. DDL requires a standalone session and fresh Member 4 tables. Do not run destructive tests on integrated production databases.

For Q9 use separate crew, equipment and cast result sets keyed by schedule_id or pre-aggregate each independently; avoid a cast × crew × equipment join. Member 5 can use the seven relations and their keys for the merged logical model.

Sources: instructor Information-Modelling-Project.docx; Scene42_Team_Work_Plan.pdf; actual Member 4 DDL, data and queries; Gemini requirements audit; Claude architecture review; local SQL Server execution evidence. AI reviews are advisory, not client evidence. Final diagrams must be manually prepared by students under the teaching assistant's rule.
