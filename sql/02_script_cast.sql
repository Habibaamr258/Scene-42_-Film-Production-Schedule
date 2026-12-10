
-- =============================================
-- Project: Scene 42 - Film Production Schedule
-- Member 2: Script & Cast Modeller
-- DBMS: Microsoft SQL Server 2022
-- Schema: scene42
-- =============================================
-- Re-run policy:
-- This DDL is intended for a fresh schema.
-- Rebuild testing must use an isolated test database.

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

-- 01. Script
CREATE TABLE scene42.script (
    script_id INT IDENTITY(1,1) NOT NULL,
    title NVARCHAR(150) NOT NULL,
    version_label NVARCHAR(20) NOT NULL
        DEFAULT N'v1',

    CONSTRAINT pk_script
        PRIMARY KEY (script_id),

    CONSTRAINT uq_script_title_version
        UNIQUE (title, version_label)
);


-- 02. Scene
CREATE TABLE scene42.scene (
    scene_id INT IDENTITY(1,1) NOT NULL,
    script_id INT NOT NULL,
    scene_number VARCHAR(10) NOT NULL,
    heading NVARCHAR(200) NOT NULL,
    setting_type VARCHAR(7) NOT NULL,
    time_of_day VARCHAR(10) NOT NULL,
    estimated_length_minutes SMALLINT NOT NULL,

    CONSTRAINT pk_scene
        PRIMARY KEY (scene_id),

    CONSTRAINT fk_scene_script
        FOREIGN KEY (script_id)
        REFERENCES scene42.script(script_id),

    CONSTRAINT uq_scene_script_number
        UNIQUE (script_id, scene_number),

    CONSTRAINT ck_scene_setting
        CHECK (setting_type IN ('INT', 'EXT', 'INT/EXT')),

    CONSTRAINT ck_scene_time
        CHECK (time_of_day IN ('DAWN', 'DAY', 'DUSK', 'NIGHT')),

    CONSTRAINT ck_scene_length
        CHECK (estimated_length_minutes > 0)
);



-- 03. Character
CREATE TABLE scene42.character (
    character_id INT IDENTITY(1,1) NOT NULL,
    script_id INT NOT NULL,
    character_name NVARCHAR(100) NOT NULL,

    CONSTRAINT pk_character
        PRIMARY KEY (character_id),

    CONSTRAINT fk_character_script
        FOREIGN KEY (script_id)
        REFERENCES scene42.script(script_id),

    CONSTRAINT uq_character_script_name
        UNIQUE (script_id, character_name)
);


-- 04. Actor
CREATE TABLE scene42.actor (
    actor_id INT IDENTITY(1,1) NOT NULL,
    full_name NVARCHAR(120) NOT NULL,

    CONSTRAINT pk_actor
        PRIMARY KEY (actor_id)
);



-- 05. Cast Assignment
CREATE TABLE scene42.cast_assignment (
    cast_assignment_id INT IDENTITY(1,1) NOT NULL,
    character_id INT NOT NULL,
    actor_id INT NOT NULL,
    version_label VARCHAR(10) NOT NULL
        DEFAULT 'MAIN',

    CONSTRAINT pk_cast_assignment
        PRIMARY KEY (cast_assignment_id),

    CONSTRAINT fk_cast_character
        FOREIGN KEY (character_id)
        REFERENCES scene42.character(character_id),

    CONSTRAINT fk_cast_actor
        FOREIGN KEY (actor_id)
        REFERENCES scene42.actor(actor_id),

    CONSTRAINT uq_cast_character_actor_version
        UNIQUE (character_id, actor_id, version_label),

    CONSTRAINT ck_cast_version
        CHECK (version_label IN
            ('MAIN', 'YOUNG', 'OLD', 'DOUBLE'))
);


-- 06. Scene Character
CREATE TABLE scene42.scene_character (
    scene_id INT NOT NULL,
    cast_assignment_id INT NOT NULL,
    is_speaking BIT NOT NULL DEFAULT 0,

    CONSTRAINT pk_scene_character
        PRIMARY KEY (scene_id, cast_assignment_id),

    CONSTRAINT fk_sc_scene
        FOREIGN KEY (scene_id)
        REFERENCES scene42.scene(scene_id),

    CONSTRAINT fk_sc_cast
        FOREIGN KEY (cast_assignment_id)
        REFERENCES scene42.cast_assignment(cast_assignment_id)
);
    COMMIT TRANSACTION;

END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
