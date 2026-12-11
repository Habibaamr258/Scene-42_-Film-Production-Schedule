-- Scene 42 | Member 4 | Synthetic sample data | SQL Server 2022 | Coordinator-reviewed fixture; SQL Server execution pending
-- Run after 02/03/04 DDL and after script_cast_data.sql and locations_schedule_data.sql.
-- Intended for empty Member 4 tables. No existing records are deleted.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    RAISERROR (N'Member 4 loader requires a standalone session.', 16, 1);
    RETURN;
END;
SET XACT_ABORT ON;

-- Guard 1: Member 4 tables must be empty.
IF EXISTS (SELECT 1 FROM scene42.crew_role)
   OR EXISTS (SELECT 1 FROM scene42.crew_member)
   OR EXISTS (SELECT 1 FROM scene42.crew_assignment)
   OR EXISTS (SELECT 1 FROM scene42.equipment)
   OR EXISTS (SELECT 1 FROM scene42.equipment_booking)
   OR EXISTS (SELECT 1 FROM scene42.actor_availability)
   OR EXISTS (SELECT 1 FROM scene42.crew_availability)
    THROW 50421, N'Member 4 tables must be empty before loading this fixture.', 1;

-- Guard 2: upstream identifiers used below must be exactly the verified ones (Member 3 uses auto-numbering).
IF EXISTS (
    SELECT 1
    FROM (VALUES
        (1, 1, 1, 1, 1, 1),
        (2, 2, 1, 1, 1, 2),
        (3, 3, 1, 6, 1, 3),
        (4, 4, 2, 6, 1, 1),
        (5, 5, 2, 6, 1, 2),
        (6, 6, 3, 3, 1, 1),
        (7, 7, 3, 3, 1, 2),
        (8, 8, 4, 2, 1, 1),
        (9, 9, 4, 1, 1, 2),
        (10, 10, 5, 6, 1, 1),
        (11, 11, 5, 5, 1, 2),
        (12, 12, 6, 5, 1, 1),
        (13, 13, 7, 3, 1, 1),
        (14, 13, 8, 3, 2, 1),
        (15, 16, 9, 8, 1, 1),
        (16, 17, 10, 8, 1, 1),
        (17, 14, 11, 4, 1, 1)) AS x (schedule_id, scene_id, day_id, location_id, part_no, shoot_order)
    LEFT JOIN scene42.scene_schedule AS ss
           ON ss.schedule_id = x.schedule_id AND ss.scene_id = x.scene_id
          AND ss.day_id = x.day_id AND ss.location_id = x.location_id
          AND ss.part_no = x.part_no AND ss.shoot_order = x.shoot_order
    LEFT JOIN scene42.shooting_day AS d ON d.day_id = ss.day_id
          AND d.shoot_date = DATEADD(day, x.day_id - 1, CONVERT(date, '20261210', 112))
    WHERE ss.schedule_id IS NULL OR d.day_id IS NULL)
   OR (SELECT COUNT(*) FROM scene42.scene_schedule) <> 17
   OR (SELECT COUNT(*) FROM scene42.actor WHERE actor_id BETWEEN 1 AND 17) <> 17
    THROW 50420, N'Upstream scene_schedule / actor differs from the verified contract; fixtures not loaded.', 1;

DECLARE @identity_table sysname = NULL;
BEGIN TRY
    BEGIN TRANSACTION;

    SET @identity_table = N'crew_role';
    SET IDENTITY_INSERT scene42.crew_role ON;
    INSERT INTO scene42.crew_role (crew_role_id, role_name) VALUES
        (1, N'DIRECTOR'),
        (2, N'DIRECTOR OF PHOTOGRAPHY'),
        (3, N'CAMERA OPERATOR'),
        (4, N'SOUND MIXER'),
        (5, N'BOOM OPERATOR'),
        (6, N'GAFFER'),
        (7, N'KEY GRIP'),
        (8, N'SCRIPT SUPERVISOR'),
        (9, N'PRODUCTION ASSISTANT'),
        (10, N'SECOND UNIT DIRECTOR');
    SET IDENTITY_INSERT scene42.crew_role OFF;
    SET @identity_table = NULL;

    SET @identity_table = N'crew_member';
    SET IDENTITY_INSERT scene42.crew_member ON;
    INSERT INTO scene42.crew_member (crew_member_id, full_name) VALUES
        (1, N'Hossam Fahmy'),
        (2, N'Nadia Kamel'),
        (3, N'Tamer Salah'),
        (4, N'Rana Mahdy'),
        (5, N'Walid Zaki'),
        (6, N'Mohamed Ali'),
        (7, N'Mohamed Ali'),
        (8, N'Heba Sherif'),
        (9, N'Samer Lotfy'),
        (10, N'Dalia Reda'),
        (11, N'Ibrahim Naguib'),
        (12, N'Mai Gamal'),
        (13, N'Yehia Sobhy'),
        (14, N'Lamia Fouad'),
        (15, N'Karim Mounir');
    SET IDENTITY_INSERT scene42.crew_member OFF;
    SET @identity_table = NULL;

    SET @identity_table = N'equipment';
    SET IDENTITY_INSERT scene42.equipment ON;
    INSERT INTO scene42.equipment (equipment_id, asset_tag, equipment_name, equipment_category) VALUES
        (1, 'CAM-A01', N'ARRI Alexa Mini A', 'CAMERA'),
        (2, 'CAM-B01', N'RED Komodo B', 'CAMERA'),
        (3, 'CAM-L01', N'Prime Lens Set', 'CAMERA'),
        (4, 'LGT-01', N'LED Panel Kit', 'LIGHTING'),
        (5, 'LGT-02', N'HMI 4K Set', 'LIGHTING'),
        (6, 'SND-01', N'Sound Kit A', 'SOUND'),
        (7, 'SND-02', N'Wireless Lav Set', 'SOUND'),
        (8, 'GRP-01', N'Dolly and Track', 'GRIP'),
        (9, 'GRP-02', N'Jib Arm', 'GRIP'),
        (10, 'VEH-01', N'Camera Truck', 'VEHICLE'),
        (11, 'VEH-02', N'Generator Van', 'VEHICLE'),
        (12, 'VEH-03', N'Picture Car 1970s Sedan', 'VEHICLE'),
        (13, 'VEH-04', N'Grip Van', 'VEHICLE'),
        (14, 'OTH-01', N'Makeup Trailer', 'OTHER'),
        (15, 'OTH-02', N'Spare Monitor Rack', 'OTHER');
    SET IDENTITY_INSERT scene42.equipment OFF;
    SET @identity_table = NULL;

    SET @identity_table = N'crew_assignment';
    SET IDENTITY_INSERT scene42.crew_assignment ON;
    INSERT INTO scene42.crew_assignment (crew_assignment_id, crew_member_id, schedule_id, crew_role_id) VALUES
        (1, 1, 1, 1),
        (2, 1, 2, 1),
        (3, 1, 3, 1),
        (4, 2, 1, 2),
        (5, 2, 2, 2),
        (6, 3, 2, 3),
        (7, 3, 12, 10),
        (8, 4, 4, 4),
        (9, 4, 5, 4),
        (10, 5, 4, 5),
        (11, 6, 6, 6),
        (12, 6, 7, 6),
        (13, 7, 6, 7),
        (14, 8, 6, 8),
        (15, 8, 6, 9),
        (16, 8, 10, 8),
        (17, 8, 11, 8),
        (18, 9, 8, 2),
        (19, 9, 9, 2),
        (20, 10, 13, 3),
        (21, 10, 14, 3),
        (22, 11, 15, 4),
        (23, 11, 16, 4),
        (24, 12, 17, 6),
        (25, 12, 12, 6),
        (26, 13, 7, 9),
        (27, 13, 3, 9),
        (28, 14, 11, 5),
        (29, 14, 10, 5),
        (30, 2, 12, 2);
    SET IDENTITY_INSERT scene42.crew_assignment OFF;
    SET @identity_table = NULL;

    SET @identity_table = N'equipment_booking';
    SET IDENTITY_INSERT scene42.equipment_booking ON;
    INSERT INTO scene42.equipment_booking (equipment_booking_id, equipment_id, schedule_id) VALUES
        (1, 1, 4),
        (2, 1, 5),
        (3, 6, 4),
        (4, 6, 5),
        (5, 4, 1),
        (6, 4, 2),
        (7, 11, 2),
        (8, 11, 3),
        (9, 1, 1),
        (10, 2, 3),
        (11, 12, 10),
        (12, 12, 11),
        (13, 10, 11),
        (14, 8, 8),
        (15, 8, 9),
        (16, 5, 6),
        (17, 5, 7),
        (18, 1, 13),
        (19, 1, 14),
        (20, 9, 13),
        (21, 9, 14),
        (22, 3, 12),
        (23, 7, 15),
        (24, 7, 16),
        (25, 13, 17),
        (26, 14, 17),
        (27, 14, 6),
        (28, 14, 7),
        (29, 4, 6),
        (30, 2, 12);
    SET IDENTITY_INSERT scene42.equipment_booking OFF;
    SET @identity_table = NULL;

    SET @identity_table = N'actor_availability';
    SET IDENTITY_INSERT scene42.actor_availability ON;
    INSERT INTO scene42.actor_availability (actor_availability_id, actor_id, unavailable_from, unavailable_to, reason) VALUES
        (1, 1, '20261217', '20261218', N'Commercial shoot'),
        (2, 1, '20261218', '20261219', N'Travel'),
        (3, 1, '20261218', '20261218', N'Medical appointment'),
        (4, 2, '20261210', '20261211', N'Family event'),
        (5, 3, '20261211', '20261211', N'Rehearsal elsewhere'),
        (6, 5, '20261213', '20261214', N'Illness'),
        (7, 15, '20261214', '20261215', N'Other production'),
        (8, 16, '20261212', '20261213', N'Holiday'),
        (9, 6, '20261226', '20261231', N'After wrap'),
        (10, 9, '20261201', '20261209', N'Before start'),
        (11, 7, '20261212', '20261212', N'Exam'),
        (12, 10, '20261213', '20261213', N'Court date'),
        (13, 4, '20261210', '20261212', N'Voice-over job'),
        (14, 14, '20261218', '20261218', N'Wedding'),
        (15, 17, '20261210', '20261224', N'No casting yet');
    SET IDENTITY_INSERT scene42.actor_availability OFF;
    SET @identity_table = NULL;

    SET @identity_table = N'crew_availability';
    SET IDENTITY_INSERT scene42.crew_availability ON;
    INSERT INTO scene42.crew_availability (crew_availability_id, crew_member_id, unavailable_from, unavailable_to, reason) VALUES
        (1, 5, '20261211', '20261211', N'Sick'),
        (2, 5, '20261211', '20261212', N'Sick leave extended'),
        (3, 1, '20261212', '20261213', N'Leave'),
        (4, 8, '20261212', '20261212', N'Personal'),
        (5, 10, '20261217', '20261217', N'Visa appointment'),
        (6, 9, '20261213', '20261214', N'Other job'),
        (7, 2, '20261225', '20261230', N'After wrap'),
        (8, 3, '20261210', '20261210', N'Travel'),
        (9, 15, '20261210', '20261224', N'Bench'),
        (10, 12, '20261220', '20261220', N'Family'),
        (11, 7, '20261201', '20261205', N'Before start'),
        (12, 6, '20261214', '20261215', N'Leave'),
        (13, 14, '20261214', '20261214', N'Course'),
        (14, 13, '20261212', '20261212', N'Illness'),
        (15, 11, '20261218', '20261219', N'Other job');
    SET IDENTITY_INSERT scene42.crew_availability OFF;
    SET @identity_table = NULL;

    IF (SELECT COUNT(*) FROM scene42.crew_role) <> 10
       OR (SELECT COUNT(*) FROM scene42.crew_member) <> 15
       OR (SELECT COUNT(*) FROM scene42.crew_assignment) <> 30
       OR (SELECT COUNT(*) FROM scene42.equipment) <> 15
       OR (SELECT COUNT(*) FROM scene42.equipment_booking) <> 30
       OR (SELECT COUNT(*) FROM scene42.actor_availability) <> 15
       OR (SELECT COUNT(*) FROM scene42.crew_availability) <> 15
        THROW 50422, N'Member 4 fixture count mismatch.', 1;

    COMMIT TRANSACTION;
    PRINT 'Member 4 sample data loaded successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    IF @identity_table IS NOT NULL
    BEGIN
        DECLARE @cleanup nvarchar(300) = N'SET IDENTITY_INSERT scene42.' + QUOTENAME(@identity_table) + N' OFF;';
        EXEC sys.sp_executesql @cleanup;
    END;
    THROW;
END CATCH;

SELECT 'crew_role' AS table_name, COUNT(*) AS total FROM scene42.crew_role
UNION ALL SELECT 'crew_member',        COUNT(*) FROM scene42.crew_member
UNION ALL SELECT 'crew_assignment',    COUNT(*) FROM scene42.crew_assignment
UNION ALL SELECT 'equipment',          COUNT(*) FROM scene42.equipment
UNION ALL SELECT 'equipment_booking',  COUNT(*) FROM scene42.equipment_booking
UNION ALL SELECT 'actor_availability', COUNT(*) FROM scene42.actor_availability
UNION ALL SELECT 'crew_availability',  COUNT(*) FROM scene42.crew_availability;
