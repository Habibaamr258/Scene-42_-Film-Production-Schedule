-- =============================================
-- Project: Scene 42 - Film Production Schedule
-- Member 5: Continuity sample data (synthetic, team-made)
-- Depends on: 02_script_cast.sql, 03_locations_schedule.sql data,
--             05_continuity.sql
-- Scene IDs 1-20 come from Member 2; schedule rows from Member 3.
-- =============================================

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'scene42.item', N'U') IS NULL
        THROW 50511, N'scene42.item is missing. Run 05_continuity.sql first.', 1;

    IF (SELECT COUNT(*) FROM scene42.scene) < 20
        THROW 50512, N'scene42.scene must contain scenes 1-20 first.', 1;

    IF EXISTS (SELECT 1 FROM scene42.item)
        THROW 50513, N'scene42.item already has data. Use a fresh database.', 1;

    SET IDENTITY_INSERT scene42.item ON;
    INSERT INTO scene42.item (item_id, item_name, item_type) VALUES
    (1,  N'Wristwatch',       'PROP'),
    (2,  N'Glass',            'PROP'),
    (3,  N'Jacket',           'COSTUME'),
    (4,  N'Notebook',         'PROP'),
    (5,  N'Bag',              'PROP'),
    (6,  N'Briefcase',        'PROP'),
    (7,  N'Phone',            'PROP'),
    (8,  N'Red scarf',        'COSTUME'),
    (9,  N'Case file',        'PROP'),
    (10, N'Reading glasses',  'PROP'),
    (11, N'Coffee cup',       'PROP'),
    (12, N'Hospital gown',    'COSTUME'),
    (13, N'Dark suit',        'COSTUME'),
    (14, N'Old photograph',   'PROP'),
    (15, N'Wedding ring',     'PROP'),
    (16, N'Umbrella',         'PROP'),
    (17, N'Glass',            'PROP'),
    (18, N'Safe house key',   'PROP');
    SET IDENTITY_INSERT scene42.item OFF;

    INSERT INTO scene42.scene_item_use (scene_id, item_id, state_note) VALUES
    -- Wristwatch: scenes 1, 4, 6 -> three different days
    (1,  1,  N'Intact, on left wrist'),
    (4,  1,  N'Cracked glass'),
    (6,  1,  N'Stopped at 3:15'),
    -- Glass (#2): scenes 1, 2 -> same day only
    (1,  2,  N'Full'),
    (2,  2,  N'Half empty'),
    -- Jacket (costume): scenes 1, 4, 6
    (1,  3,  N'Clean'),
    (4,  3,  N'Torn sleeve'),
    (6,  3,  N'Torn sleeve, muddy'),
    -- Notebook: one scene shot over two days (scene 13 parts 1 and 2)
    (13, 4,  N'Open, blank page'),
    -- Bag: scene 15 is not scheduled
    (15, 5,  N'Closed'),
    -- Briefcase: scenes 4, 5 -> same day
    (4,  6,  N'Locked'),
    (5,  6,  N'Open, empty'),
    -- Phone: scenes 3 and 8 -> two days
    (3,  7,  N'Screen on'),
    (8,  7,  N'Screen cracked'),
    -- Red scarf (costume): scenes 12, 13
    (12, 8,  N'Worn'),
    (13, 8,  N'Dirty'),
    -- Case file: scenes 3, 5, 10 -> three different days
    (3,  9,  N'Sealed'),
    (5,  9,  N'Opened'),
    (10, 9,  N'Pages missing'),
    -- Reading glasses: scenes 7, 9 -> two days
    (7,  10, N'Folded'),
    (9,  10, N'One lens broken'),
    -- Coffee cup: scenes 8, 9 -> same day
    (8,  11, N'Full'),
    (9,  11, N'Empty'),
    -- Hospital gown (costume): scene 10 only
    (10, 12, N'Clean'),
    -- Dark suit (costume): scenes 2, 9, 14
    (2,  13, N'Pressed'),
    (9,  13, N'Wet'),
    (14, 13, N'Wrinkled'),
    -- Old photograph: scenes 11, 12 -> two days
    (11, 14, N'Whole'),
    (12, 14, N'Torn in half'),
    -- Wedding ring: scenes 6, 7 (same day), 16, 17 -> three days, four scenes
    (6,  15, N'On finger'),
    (7,  15, N'In pocket'),
    (16, 15, N'On finger'),
    (17, 15, N'Missing'),
    -- Umbrella (item 16): never used
    -- Glass (#17, same name as item 2): scenes 12, 13 (scene 13 has two parts)
    (12, 17, N'Full'),
    (13, 17, N'Shattered'),
    -- Safe house key: scenes 15, 19 -> both unscheduled
    (15, 18, N'Hidden under mat'),
    (19, 18, N'In hand');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
