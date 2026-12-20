-- =============================================
-- Project: Scene 42 - Film Production Schedule
-- Member 5: Continuity (Prop / Costume items)
-- DBMS: Microsoft SQL Server 2022
-- Schema: scene42
-- =============================================
-- Depends on: scene42.scene (Member 2)
-- Re-run policy: fresh schema only. Stops with an error if the
-- continuity tables already exist. It never drops anything.

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Dependency guard
    IF OBJECT_ID(N'scene42.scene', N'U') IS NULL
        THROW 50501, N'scene42.scene is missing. Run 02_script_cast.sql first.', 1;

    -- Re-run guard
    IF OBJECT_ID(N'scene42.item', N'U') IS NOT NULL
       OR OBJECT_ID(N'scene42.scene_item_use', N'U') IS NOT NULL
        THROW 50502, N'Continuity tables already exist. Use a fresh schema.', 1;

    -- 01. Item (one row per distinct physical prop or costume piece)
    CREATE TABLE scene42.item (
        item_id   INT IDENTITY(1,1) NOT NULL,
        item_name NVARCHAR(120) NOT NULL,
        item_type VARCHAR(10)   NOT NULL,

        CONSTRAINT pk_item
            PRIMARY KEY (item_id),

        CONSTRAINT ck_item_type
            CHECK (item_type IN ('PROP', 'COSTUME')),

        CONSTRAINT ck_item_name
            CHECK (LEN(LTRIM(RTRIM(item_name))) > 0)
    );

    -- 02. Scene Item Use (one row per scene + item pair, with its state)
    CREATE TABLE scene42.scene_item_use (
        scene_id   INT NOT NULL,
        item_id    INT NOT NULL,
        state_note NVARCHAR(250) NULL,

        CONSTRAINT pk_scene_item_use
            PRIMARY KEY (scene_id, item_id),

        CONSTRAINT fk_siu_scene
            FOREIGN KEY (scene_id)
            REFERENCES scene42.scene(scene_id),

        CONSTRAINT fk_siu_item
            FOREIGN KEY (item_id)
            REFERENCES scene42.item(item_id),

        CONSTRAINT ck_siu_state_note
            CHECK (state_note IS NULL OR LEN(LTRIM(RTRIM(state_note))) > 0)
    );

    CREATE INDEX ix_siu_item
        ON scene42.scene_item_use (item_id);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
