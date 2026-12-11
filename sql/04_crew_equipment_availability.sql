-- =============================================
-- Project: Scene 42 - Film Production Schedule
-- Member 4: Crew, Equipment & Availability
-- DBMS: Microsoft SQL Server 2022
-- Schema: scene42
-- Coordinator-reviewed implementation candidate; team policy approval pending.
-- Execute in a standalone session with no active transaction.
-- Run order: 01_skeleton.sql -> 02_script_cast.sql -> 03_locations_schedule.sql -> THIS FILE
-- Re-run policy: fresh schema only. If any Member 4 table exists, the script stops (error 50412)
-- and changes nothing. No DROP statements. No change to Member 2 or Member 3 objects.
-- =============================================
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    RAISERROR (N'Member 4 DDL requires a standalone session with no active transaction.', 16, 1);
    RETURN;
END;
SET XACT_ABORT ON;

-- Pre-flight (outside the transaction): THROW here ends the batch before any change is made.
IF OBJECT_ID(N'scene42.actor', N'U') IS NULL
   OR OBJECT_ID(N'scene42.scene_schedule', N'U') IS NULL
    THROW 50410, N'Member 4 DDL requires scene42.actor (Member 2) and scene42.scene_schedule (Member 3). Run 02 and 03 first.', 1;

IF OBJECT_ID(N'scene42.crew_role', N'U')          IS NOT NULL
   OR OBJECT_ID(N'scene42.crew_member', N'U')       IS NOT NULL
   OR OBJECT_ID(N'scene42.crew_assignment', N'U')   IS NOT NULL
   OR OBJECT_ID(N'scene42.equipment', N'U')         IS NOT NULL
   OR OBJECT_ID(N'scene42.equipment_booking', N'U') IS NOT NULL
   OR OBJECT_ID(N'scene42.actor_availability', N'U') IS NOT NULL
   OR OBJECT_ID(N'scene42.crew_availability', N'U') IS NOT NULL
    THROW 50412, N'One or more Member 4 tables already exist. This script is for a fresh schema only.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 01. Crew role (lookup)
    CREATE TABLE scene42.crew_role (
        crew_role_id INT IDENTITY(1,1) NOT NULL,
        role_name    NVARCHAR(60) NOT NULL,

        CONSTRAINT pk_crew_role
            PRIMARY KEY (crew_role_id),
        CONSTRAINT uq_crew_role_name
            UNIQUE (role_name),
        CONSTRAINT ck_crew_role_name_not_blank
            CHECK (LEN(LTRIM(RTRIM(role_name))) > 0)
    );

    -- 02. Crew member (duplicate names permitted)
    CREATE TABLE scene42.crew_member (
        crew_member_id INT IDENTITY(1,1) NOT NULL,
        full_name      NVARCHAR(120) NOT NULL,

        CONSTRAINT pk_crew_member
            PRIMARY KEY (crew_member_id),
        CONSTRAINT ck_crew_member_name_not_blank
            CHECK (LEN(LTRIM(RTRIM(full_name))) > 0)
    );

    -- 03. Equipment (vehicles are category VEHICLE)
    CREATE TABLE scene42.equipment (
        equipment_id       INT IDENTITY(1,1) NOT NULL,
        asset_tag          VARCHAR(20)  NOT NULL,
        equipment_name     NVARCHAR(100) NOT NULL,
        equipment_category VARCHAR(10)  NOT NULL,

        CONSTRAINT pk_equipment
            PRIMARY KEY (equipment_id),
        CONSTRAINT uq_equipment_asset_tag
            UNIQUE (asset_tag),
        CONSTRAINT ck_equipment_asset_tag_not_blank
            CHECK (LEN(LTRIM(RTRIM(asset_tag))) > 0),
        CONSTRAINT ck_equipment_category
            CHECK (equipment_category IN ('CAMERA', 'LIGHTING', 'SOUND', 'GRIP', 'VEHICLE', 'OTHER')),
        CONSTRAINT ck_equipment_name_not_blank
            CHECK (LEN(LTRIM(RTRIM(equipment_name))) > 0)
    );

    -- 04. Crew assignment (scene-part grain; shooting day is derived via scene_schedule.day_id)
    CREATE TABLE scene42.crew_assignment (
        crew_assignment_id INT IDENTITY(1,1) NOT NULL,
        crew_member_id     INT NOT NULL,
        schedule_id        INT NOT NULL,
        crew_role_id       INT NOT NULL,

        CONSTRAINT pk_crew_assignment
            PRIMARY KEY (crew_assignment_id),
        CONSTRAINT fk_crew_assignment_member
            FOREIGN KEY (crew_member_id)
            REFERENCES scene42.crew_member (crew_member_id),
        CONSTRAINT fk_crew_assignment_schedule
            FOREIGN KEY (schedule_id)
            REFERENCES scene42.scene_schedule (schedule_id),
        CONSTRAINT fk_crew_assignment_role
            FOREIGN KEY (crew_role_id)
            REFERENCES scene42.crew_role (crew_role_id),
        CONSTRAINT uq_crew_assignment_member_schedule_role
            UNIQUE (crew_member_id, schedule_id, crew_role_id)
    );

    -- 05. Equipment booking (scene-part grain)
    CREATE TABLE scene42.equipment_booking (
        equipment_booking_id INT IDENTITY(1,1) NOT NULL,
        equipment_id         INT NOT NULL,
        schedule_id          INT NOT NULL,

        CONSTRAINT pk_equipment_booking
            PRIMARY KEY (equipment_booking_id),
        CONSTRAINT fk_equipment_booking_equipment
            FOREIGN KEY (equipment_id)
            REFERENCES scene42.equipment (equipment_id),
        CONSTRAINT fk_equipment_booking_schedule
            FOREIGN KEY (schedule_id)
            REFERENCES scene42.scene_schedule (schedule_id),
        CONSTRAINT uq_equipment_booking_equipment_schedule
            UNIQUE (equipment_id, schedule_id)
    );

    -- 06. Actor availability (unavailable periods, inclusive; overlaps allowed, exact duplicates rejected)
    CREATE TABLE scene42.actor_availability (
        actor_availability_id INT IDENTITY(1,1) NOT NULL,
        actor_id              INT NOT NULL,
        unavailable_from      DATE NOT NULL,
        unavailable_to        DATE NOT NULL,
        reason                NVARCHAR(100) NULL,

        CONSTRAINT pk_actor_availability
            PRIMARY KEY (actor_availability_id),
        CONSTRAINT fk_actor_availability_actor
            FOREIGN KEY (actor_id)
            REFERENCES scene42.actor (actor_id),
        CONSTRAINT uq_actor_availability_period
            UNIQUE (actor_id, unavailable_from, unavailable_to),
        CONSTRAINT ck_actor_availability_period
            CHECK (unavailable_from <= unavailable_to)
    );

    -- 07. Crew availability (same rules)
    CREATE TABLE scene42.crew_availability (
        crew_availability_id INT IDENTITY(1,1) NOT NULL,
        crew_member_id       INT NOT NULL,
        unavailable_from     DATE NOT NULL,
        unavailable_to       DATE NOT NULL,
        reason               NVARCHAR(100) NULL,

        CONSTRAINT pk_crew_availability
            PRIMARY KEY (crew_availability_id),
        CONSTRAINT fk_crew_availability_member
            FOREIGN KEY (crew_member_id)
            REFERENCES scene42.crew_member (crew_member_id),
        CONSTRAINT uq_crew_availability_period
            UNIQUE (crew_member_id, unavailable_from, unavailable_to),
        CONSTRAINT ck_crew_availability_period
            CHECK (unavailable_from <= unavailable_to)
    );

    -- FK-supporting indexes only where no UNIQUE key already leads with the FK column
    CREATE NONCLUSTERED INDEX ix_crew_assignment_schedule
        ON scene42.crew_assignment (schedule_id);
    CREATE NONCLUSTERED INDEX ix_crew_assignment_role
        ON scene42.crew_assignment (crew_role_id);
    CREATE NONCLUSTERED INDEX ix_equipment_booking_schedule
        ON scene42.equipment_booking (schedule_id);

    -- Post-condition: all seven tables exist before COMMIT
    IF (SELECT COUNT(*)
        FROM sys.tables AS t
        JOIN sys.schemas AS sch ON sch.schema_id = t.schema_id
        WHERE sch.name = N'scene42'
          AND t.name IN (N'crew_role', N'crew_member', N'crew_assignment', N'equipment',
                         N'equipment_booking', N'actor_availability', N'crew_availability')) <> 7
        THROW 50413, N'Member 4 post-condition failed: expected 7 tables.', 1;

    COMMIT TRANSACTION;
    PRINT 'Member 4 schema created: 7 tables.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
