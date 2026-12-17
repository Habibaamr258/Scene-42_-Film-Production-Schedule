-- =============================================
-- Project: Scene 42 - Film Production Schedule
-- Member 6: Database Foundation (clean rebuild)
-- DBMS: Microsoft SQL Server 2022 | Schema: scene42
-- =============================================
-- Purpose: make the build repeatable from scratch.
-- Members 2-5 DDL scripts stop with an error if their tables already exist,
-- so this file drops every project table first (children before parents).
-- It never touches other databases or other schemas.
SET NOCOUNT ON;

-- 1) Create the project schema if it does not exist
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'scene42')
    EXEC('CREATE SCHEMA scene42');

-- 2) Drop all project tables, children first (reverse dependency order)
DROP TABLE IF EXISTS scene42.scene_item_use;      -- M5
DROP TABLE IF EXISTS scene42.item;                -- M5
DROP TABLE IF EXISTS scene42.equipment_booking;   -- M4
DROP TABLE IF EXISTS scene42.crew_assignment;     -- M4
DROP TABLE IF EXISTS scene42.actor_availability;  -- M4
DROP TABLE IF EXISTS scene42.crew_availability;   -- M4
DROP TABLE IF EXISTS scene42.equipment;           -- M4
DROP TABLE IF EXISTS scene42.crew_member;         -- M4
DROP TABLE IF EXISTS scene42.crew_role;           -- M4
DROP TABLE IF EXISTS scene42.scene_schedule;      -- M3
DROP TABLE IF EXISTS scene42.call_sheet;          -- M3
DROP TABLE IF EXISTS scene42.location_travel;     -- M3
DROP TABLE IF EXISTS scene42.permit;              -- M3
DROP TABLE IF EXISTS scene42.shooting_day;        -- M3
DROP TABLE IF EXISTS scene42.location;            -- M3
DROP TABLE IF EXISTS scene42.scene_character;     -- M2
DROP TABLE IF EXISTS scene42.cast_assignment;     -- M2
DROP TABLE IF EXISTS scene42.actor;               -- M2
DROP TABLE IF EXISTS scene42.character;           -- M2
DROP TABLE IF EXISTS scene42.scene;               -- M2
DROP TABLE IF EXISTS scene42.script;              -- M2

-- 3) Verify: schema exists and holds no tables yet
SELECT s.name AS schema_name,
       (SELECT COUNT(*) FROM sys.tables t WHERE t.schema_id = s.schema_id) AS tables_in_schema
FROM sys.schemas s
WHERE s.name = 'scene42';
