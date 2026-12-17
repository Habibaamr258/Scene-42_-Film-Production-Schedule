-- ==========================================
-- Project: Scene 42 - Film Production Schedule
-- Member 6: Sample Data Loading
-- ==========================================
-- Load order matters: M4 data checks the exact IDs created by M2/M3 data,
-- and M5 data needs scenes 1-20. Every file gets its own batch (GO).
:r data\script_cast_data.sql
GO
:r data\locations_schedule_data.sql
GO
:r data\crew_equipment_data.sql
GO
:r data\continuity_data.sql
GO
