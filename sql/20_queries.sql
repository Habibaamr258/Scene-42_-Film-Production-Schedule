-- ==========================================
-- Project: Scene 42 - Project Queries Q1-Q9
-- Member 6: Query Integration
-- ==========================================
-- Q1  Scenes requiring a given actor on a given day ........ script_cast_queries.sql (M2)
-- Q2  Days a location permit has expired / no valid permit .. locations_schedule_queries.sql (M3)
-- Q3  Props used in scenes shot on different days ........... continuity_queries.sql (M5)
-- Q4  Scenes still shootable if an actor is unavailable ..... crew_equipment_queries.sql (M4)
-- Q5  Scenes not scheduled yet .............................. locations_schedule_queries.sql (M3)
-- Q6  Same-day crew/equipment use (double-booking risk) ..... crew_equipment_queries.sql (M4)
-- Q7  Scenes per location and shooting day .................. locations_schedule_queries.sql (M3)
-- Q8  Cast list per scene + actors ranked by shooting days .. script_cast_queries.sql (M2)
-- Q9  Full call sheet for one shooting day .................. q9_call_sheet.sql (M6)
:r sql\script_cast_queries.sql
GO
:r sql\locations_schedule_queries.sql
GO
:r sql\continuity_queries.sql
GO
:r sql\crew_equipment_queries.sql
GO
:r sql\q9_call_sheet.sql
GO
