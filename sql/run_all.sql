-- =============================================
-- Scene 42 - Main execution file (Member 6)
-- Run from the REPOSITORY ROOT with sqlcmd (see README, "How to build"):
--   sqlcmd -S .\SQLEXPRESS -E -d Scene42 -i sql\run_all.sql
-- Each file is followed by GO so every script runs as its own batch.
-- =============================================
IF DB_ID('Scene42') IS NULL CREATE DATABASE Scene42;   -- لو الداتابيز مش موجودة، اعملها
GO
USE Scene42;                                            -- ادخلي جواها
GO

:on error exit

PRINT '== Step 1: schema + clean slate';
:r sql\01_skeleton.sql
GO

PRINT '== Step 2: create tables (M2 -> M3 -> M4 -> M5)';
:r sql\02_script_cast.sql
GO
:r sql\03_locations_schedule.sql
GO
:r sql\04_crew_equipment_availability.sql
GO
:r sql\05_continuity.sql
GO

PRINT '== Step 3: load sample data';
:r sql\10_load_sample_data.sql
GO

PRINT '== Step 4: run project queries Q1-Q9';
:r sql\20_queries.sql
GO
