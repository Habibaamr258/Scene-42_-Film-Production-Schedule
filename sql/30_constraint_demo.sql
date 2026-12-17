-- ==========================================
-- Member 6: Constraint demo (NOT part of run_all.sql)
-- Each statement below SHOULD FAIL. The database rejects the row and nothing is saved.
-- Run after a full build:  sqlcmd -S .\SQLEXPRESS -E -d Scene42 -i sql\30_constraint_demo.sql
-- ==========================================
SET NOCOUNT ON;

PRINT '1) UNIQUE: second shooting day with an existing date';
BEGIN TRY
    INSERT INTO scene42.shooting_day (shoot_date) VALUES ('2026-12-10');
    PRINT '   !! ACCEPTED (unexpected)';
END TRY
BEGIN CATCH PRINT '   REJECTED: ' + ERROR_MESSAGE(); END CATCH;

PRINT '2) CHECK: call_time after wrap_time (day 12 has no call sheet yet)';
BEGIN TRY
    INSERT INTO scene42.call_sheet (day_id, call_time, wrap_time) VALUES (12, '20:00', '06:00');
    PRINT '   !! ACCEPTED (unexpected)';
END TRY
BEGIN CATCH PRINT '   REJECTED: ' + ERROR_MESSAGE(); END CATCH;

PRINT '3) FOREIGN KEY: schedule a scene that does not exist (scene 999)';
BEGIN TRY
    INSERT INTO scene42.scene_schedule (scene_id, day_id, location_id, part_no, shoot_order)
    VALUES (999, 1, 1, 1, 9);
    PRINT '   !! ACCEPTED (unexpected)';
END TRY
BEGIN CATCH PRINT '   REJECTED: ' + ERROR_MESSAGE(); END CATCH;

PRINT '4) CHECK: permit that ends before it starts';
BEGIN TRY
    INSERT INTO scene42.permit (location_id, issuing_authority, valid_from, valid_to)
    VALUES (1, 'Demo', '2026-12-31', '2026-12-01');
    PRINT '   !! ACCEPTED (unexpected)';
END TRY
BEGIN CATCH PRINT '   REJECTED: ' + ERROR_MESSAGE(); END CATCH;

PRINT '5) UNIQUE: book the same equipment twice for the same scene part';
BEGIN TRY
    INSERT INTO scene42.equipment_booking (equipment_id, schedule_id)
    SELECT TOP 1 equipment_id, schedule_id FROM scene42.equipment_booking ORDER BY equipment_booking_id;
    PRINT '   !! ACCEPTED (unexpected)';
END TRY
BEGIN CATCH PRINT '   REJECTED: ' + ERROR_MESSAGE(); END CATCH;

PRINT '--- Deliberately NOT blocked (team decision Q05): scheduling at a location whose permit is expired.';
PRINT '--- It is accepted and reported by Q2 instead.';
