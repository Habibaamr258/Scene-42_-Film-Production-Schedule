# Scene 42 — System Architecture & Design (Bonus Deliverable)

- **Project:** Idea 9 — Scene 42: A Film Production Schedule
- **Scope:** Microservices & System Architecture mapped directly to the 21-table `scene42` relational model (`sql/01_skeleton.sql`).
- **Page Budget:** Designed to fit within **8 pages** when exported to PDF (`docs/bonus_system_design.pdf`).

---

## 1. Services & Table Ownership

The system is decomposed into **5 business-area services** (not one service per table). Every one of the **21 tables** in the `scene42` schema belongs to **exactly one** owner service:

| # | Service Name | Responsibility (One Sentence) | Owned Tables (`scene42.*`) | Main Operations |
| :- | :--- | :--- | :--- | :--- |
| **1** | **Script & Cast Service** | Manages scripts, scenes, fictional characters, actors, and many-to-many casting assignments. | `script`, `scene`, `character`, `actor`, `cast_assignment`, `scene_character` *(6 tables)* | `createScene`, `assignActorToCharacter`, `linkCharacterToScene`, `getScenesByActor` |
| **2** | **Locations & Permits Service** | Manages filming locations, inter-location travel times, and time-bounded shooting permits. | `location`, `permit`, `location_travel` *(3 tables)* | `registerLocation`, `issuePermit`, `validatePermitForDate`, `getTravelTime` |
| **3** | **Scheduling & Call Sheet Service** | Manages shooting days, scene-to-day scheduling (including multi-part shoots), and daily call sheets. | `shooting_day`, `scene_schedule`, `call_sheet` *(3 tables)* | `scheduleScenePart`, `rescheduleScene`, `generateCallSheet`, `flagAffectedScenes` |
| **4** | **Resources & Availability Service** | Manages crew roles, crew/actor unavailability windows, daily crew assignments, and equipment/vehicle bookings. | `crew_role`, `crew_member`, `equipment`, `crew_availability`, `actor_availability`, `crew_assignment`, `equipment_booking` *(7 tables)* | `recordUnavailability`, `assignCrewToScene`, `bookEquipment`, `detectDoubleBookings` |
| **5** | **Continuity Service** | Tracks props and costumes and their per-scene physical state notes across out-of-order shooting days. | `item`, `scene_item_use` *(2 tables)* | `registerItem`, `recordSceneItemState`, `getMultiDayContinuityProps` |

**Total Owned Tables:** `6 + 3 + 3 + 7 + 2 = 21 tables` (100% of `scene42` schema; zero unowned or shared-write tables).

---

## 2. System Architecture Diagram

```mermaid
flowchart TB
    subgraph Clients["Clients"]
        WEB["Web App (Producer / 1st AD)"]
        MOB["Mobile App (Actors / Crew)"]
        ADM["Admin Portal (Line Producer)"]
    end

    GW["API Gateway (Auth, Rate Limit, Routing)"]
    IDP["Identity Provider (JWT / OAuth2)"]

    WEB & MOB & ADM -->|"HTTPS / REST"| GW
    GW <-->|"Verify JWT & Roles"| IDP

    subgraph Services["Domain Microservices"]
        S1["Script & Cast Service"]
        S2["Locations & Permits Service"]
        S3["Scheduling & Call Sheet Service"]
        S4["Resources & Availability Service"]
        S5["Continuity Service"]
    end

    GW -->|"REST (Sync)"| S1 & S2 & S3 & S4 & S5

    DB1[("Script & Cast DB")]
    DB2[("Locations & Permits DB")]
    DB3[("Scheduling DB")]
    DB4[("Resources DB")]
    DB5[("Continuity DB")]

    S1 --- DB1
    S2 --- DB2
    S3 --- DB3
    S4 --- DB4
    S5 --- DB5

    CACHE[("Redis Cache\n(Daily Call Sheets & Permits)")]
    S3 <-->|"Read/Invalidate Call Sheet"| CACHE
    S2 <-->|"Cache Active Permits"| CACHE

    MQ[["Message Broker (RabbitMQ / Kafka)"]]
    S4 -->|"Async Event: ActorUnavailable"| MQ
    S3 -->|"Async Event: CallSheetUpdated"| MQ
    S2 -->|"Async Event: PermitExpired"| MQ
    MQ -->|"Consume: ActorUnavailable"| S3
    MQ -->|"Consume: CallSheetUpdated / PermitExpired"| NOTIF

    subgraph External["External Systems"]
        NOTIF["SMS / Email Service (SendGrid / Twilio)"]
        MAPS["Maps API (Travel Time)"]
        S3EXT["File Storage (S3: Scripts & PDFs)"]
    end

    S1 -->|"Store Script PDFs"| S3EXT
    S2 -->|"Fetch Travel Minutes"| MAPS
    S3 -->|"Export Call Sheet PDF"| S3EXT
```

- **Synchronous calls (REST / HTTPS):** Client → API Gateway → Microservices; Gateway → Identity Provider; Service → Redis Cache / External Maps & S3.
- **Asynchronous messages (Events via Broker):** `ActorUnavailable`, `CallSheetUpdated`, `PermitExpired` published to the Message Broker so downstream services react without tight coupling.

---

## 3. Cross-Service Communication (Query Q1 & Query Q9)

### Example 1: Required Query Q1 — *"Scenes that need Actor A on Day D"*
This query spans **two services**: **Scheduling & Call Sheet Service** (owns `shooting_day`, `scene_schedule`) and **Script & Cast Service** (owns `scene`, `scene_character`, `cast_assignment`, `character`, `actor`).

- **How it is answered (Hybrid: Sync API Composition + Event-Carried Read Model):**
  1. **Primary (Synchronous API Composition at Gateway / Scheduling Service):**
     - Client sends `GET /api/v1/schedule/scenes?actorId=A&date=D` to the **API Gateway**.
     - Gateway routes to **Scheduling & Call Sheet Service**, which queries `shooting_day` + `scene_schedule` for `date = D` to get the list of scheduled `scene_id`s.
     - **Scheduling Service** makes a synchronous **REST/gRPC** call to **Script & Cast Service** (`POST /internal/cast/scenes-for-actor` with `{ actorId: A, sceneIds: [...] }`).
     - **Script & Cast Service** joins `scene_character` → `cast_assignment` → `character` → `actor` and returns the matching scenes.
  2. **Asynchronous Event Sync (for Q9 Call Sheet & Resilience):**
     - Whenever **Script & Cast Service** updates a `cast_assignment` or `scene_character`, it publishes a `CastUpdated` event to the **Message Broker**.
     - **Scheduling & Call Sheet Service** maintains a lightweight read-only projection (`scene_id → actor_ids`) in its local cache/read-store so that **Q9 (Full Call Sheet)** can still render even if Script & Cast Service is temporarily slow.

---

## 4. Design Patterns (5 Patterns Linked to Scene 42)

| # | Pattern | Category | Problem in Scene 42 | Where Used (Service / Class) |
| :- | :--- | :--- | :--- | :--- |
| **1** | **API Gateway** | Architectural | 3 client types (Web, Mobile, Admin) must not call 5 internal services directly or duplicate JWT auth. | Edge layer (`ApiGateway`) routing to all 5 services. |
| **2** | **Database per Service + Pub/Sub** | Architectural | Each domain (`Cast`, `Schedule`, `Resources`) must evolve independently while reacting to last-minute changes (`ActorUnavailable`). | All 5 services + `MessageBroker` (`ActorUnavailable` event). |
| **3** | **Strategy** | Object-Oriented | Conflict validation rules differ by resource type: Actors/Crew check date-range `availability` tables, while Equipment checks `UNIQUE(equipment_id, day_id)` and Locations check `Permit` validity. | **Resources & Locations Services**: `ConflictCheckStrategy` interface (`ActorAvailabilityStrategy`, `EquipmentBookingStrategy`, `PermitValidityStrategy`). |
| **4** | **Observer** | Object-Oriented | When an actor marks themselves unavailable or a permit expires, multiple targets (affected scenes, call sheet cache, SMS/Email notifications) must update automatically. | **Scheduling Service**: `ScheduleSubject` notifies `CallSheetCacheObserver`, `AffectedSceneFlagObserver`, `NotificationObserver`. |
| **5** | **State** | Object-Oriented | A `SceneSchedule` row transitions through lifecycle states (`DRAFT` → `SCHEDULED` → `AT_RISK` → `RESCHEDULED` / `SHOT`), each allowing different actions (e.g., `AT_RISK` blocks final Call Sheet sign-off). | **Scheduling Service**: `SceneScheduleContext` + `ScheduleState` (`DraftState`, `ScheduledState`, `AtRiskState`, `ShotState`). |

### Class Diagram (Strategy, Observer & State in Scene 42)

```mermaid
classDiagram
    class ConflictCheckStrategy {
        <<interface>>
        +hasConflict(entityId, shootDate) bool
    }
    class ActorAvailabilityStrategy {
        +hasConflict(actorId, shootDate) bool
    }
    class EquipmentBookingStrategy {
        +hasConflict(equipmentId, shootDate) bool
    }
    class PermitValidityStrategy {
        +hasConflict(locationId, shootDate) bool
    }
    ConflictCheckStrategy <|.. ActorAvailabilityStrategy
    ConflictCheckStrategy <|.. EquipmentBookingStrategy
    ConflictCheckStrategy <|.. PermitValidityStrategy

    class ScheduleSubject {
        -observers: List~ScheduleObserver~
        +attach(o: ScheduleObserver)
        +notifyActorUnavailable(actorId, from, to)
    }
    class ScheduleObserver {
        <<interface>>
        +onActorUnavailable(actorId, from, to)
    }
    class CallSheetCacheObserver {
        +onActorUnavailable(actorId, from, to)
    }
    class NotificationObserver {
        +onActorUnavailable(actorId, from, to)
    }
    ScheduleSubject o--> ScheduleObserver
    ScheduleObserver <|.. CallSheetCacheObserver
    ScheduleObserver <|.. NotificationObserver

    class SceneScheduleContext {
        -state: ScheduleState
        +markAtRisk()
        +reschedule(newDayId)
    }
    class ScheduleState {
        <<interface>>
        +markAtRisk(ctx)
        +reschedule(ctx, newDayId)
    }
    SceneScheduleContext --> ScheduleState
```

---

## 5. Critical Flow: Actor Becomes Unavailable → Affected Scenes & Call Sheet Update

**Flow:** *"An actor becomes unavailable: find the affected scenes and update the call sheet."*

```mermaid
sequenceDiagram
    actor Actor as Actor / Agent
    participant GW as API Gateway
    participant RES as Resources Service
    participant MQ as Message Broker
    participant SCH as Scheduling Service
    participant CAST as Script & Cast Service
    participant CACHE as Redis Cache
    participant NOTIF as Notification Service

    Actor->>GW: POST /availability/unavailable (actor_id, from, to)
    GW->>RES: Forward + JWT Role Check
    RES->>RES: Save to actor_availability (DB)
    RES-->>MQ: Publish ActorUnavailable(actor_id, from, to)
    RES-->>GW: 201 Created (Unavailability Recorded)
    GW-->>Actor: Confirmation

    MQ->>SCH: Deliver ActorUnavailable
    SCH->>CAST: Sync REST: GET /cast/scenes?actor_id=...
    CAST-->>SCH: Return scene_ids needing actor_id
    SCH->>SCH: Query scene_schedule for dates in [from, to]
    SCH->>SCH: Mark affected scene_schedule rows AT_RISK & update call_sheet
    SCH->>CACHE: Invalidate cached Call Sheet for affected day_ids
    SCH-->>MQ: Publish CallSheetUpdated(day_ids, affected_scenes)
    MQ->>NOTIF: Deliver CallSheetUpdated
    NOTIF-->>Actor: Alert Producer & 1st AD (SMS / Email)
```

### What Happens If a Service in the Flow Is Down?
1. **If `Resources Service` is down:** The API Gateway returns `503 Service Unavailable` with a retry-after header; no partial unavailability is saved.
2. **If `Script & Cast Service` is down when `Scheduling Service` processes `ActorUnavailable`:**
   - `Scheduling Service` uses a **Circuit Breaker** and falls back to its **local event-synced cast projection** (populated from `CastUpdated` events) to still identify affected scenes and flag the Call Sheet `AT_RISK (UNVERIFIED_CAST)`.
   - If the projection is also stale, the message is **nacked / dead-lettered (DLQ)** in the Message Broker and retried automatically with exponential backoff—no unavailability record is lost.
3. **If `Notification Service` is down:** `CallSheetUpdated` stays durably in the **Message Broker queue** until `Notification Service` recovers, while the database and Call Sheet in Redis are already safely updated.

---

## 6. Security & Role-Based Access Control (RBAC)

| Role | What They Can See | What They Can Do | Where Checked |
| :--- | :--- | :--- | :--- |
| **Producer / Line Producer** | All scripts, schedules, permits, crew, equipment, continuity, conflict reports. | Full CRUD on schedules, approve reshoots, override draft warnings. | **API Gateway** (JWT signature + `role=PRODUCER`) + **Service RBAC**. |
| **1st Assistant Director (1st AD)** | Full shooting schedule, call sheets, cast/crew availability, continuity notes. | Create/edit `scene_schedule`, generate/publish `call_sheet`, assign crew & equipment. | **API Gateway** + **Scheduling & Resources Services**. |
| **Location Manager** | Locations, permits, travel times, scheduled location dates. | Add/renew `permit`, update `location_travel`, view `Q2` expired permit alerts. | **API Gateway** + **Locations Service**. |
| **Casting Director** | Script, scenes, characters, actors, `cast_assignment`. | Manage `actor`, `character`, `cast_assignment`; view actor conflicts. | **API Gateway** + **Script & Cast Service**. |
| **Continuity Supervisor** | Scenes, shooting order, `item` (props/costumes), `scene_item_use`. | Update `state_note` per scene/item; view `Q3` multi-day continuity alerts. | **API Gateway** + **Continuity Service**. |
| **Actor / Crew Member** | Own `call_sheet` times, own assigned scenes, own `availability` periods. | Submit own `actor_availability` / `crew_availability` (cannot edit others' records or schedules). | **API Gateway** (JWT `user_id`) + **Ownership check** in Resources Service (`request.actor_id == token.sub`). |
