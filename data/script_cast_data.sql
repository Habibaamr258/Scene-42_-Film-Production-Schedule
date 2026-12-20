-- Scene 42 | Member 2 | Synthetic sample data | SQL Server 2022
-- Run after Member 2 DDL and before Member 3 data.
-- Intended for an empty dataset. No existing records are deleted.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM scene42.script) OR EXISTS (SELECT 1 FROM scene42.scene)
 OR EXISTS (SELECT 1 FROM scene42.character) OR EXISTS (SELECT 1 FROM scene42.actor)
 OR EXISTS (SELECT 1 FROM scene42.cast_assignment) OR EXISTS (SELECT 1 FROM scene42.scene_character)
    THROW 50001, 'Member 2 tables must be empty before loading this fixture.', 1;
BEGIN TRY
BEGIN TRANSACTION;
SET IDENTITY_INSERT scene42.script ON;
INSERT INTO scene42.script (script_id,title,version_label) VALUES (1,N'The Last Witness',N'v1');
SET IDENTITY_INSERT scene42.script OFF;
SET IDENTITY_INSERT scene42.scene ON;
INSERT INTO scene42.scene (scene_id,script_id,scene_number,heading,setting_type,time_of_day,estimated_length_minutes) VALUES
(1,1,'1',N'EXT. CAIRO TOWER - DAWN','EXT','DAWN',2),
(2,1,'2',N'EXT. CAIRO TOWER - DAY','EXT','DAY',3),
(3,1,'3',N'INT. INVESTIGATION OFFICE - DAY','INT','DAY',4),
(4,1,'4',N'INT. INTERVIEW ROOM - DAY','INT','DAY',5),
(5,1,'5',N'INT. ARCHIVE ROOM - NIGHT','INT','NIGHT',3),
(6,1,'6',N'INT. MAADI VILLA - DAY','INT','DAY',4),
(7,1,'7',N'INT. MAADI VILLA - NIGHT','INT','NIGHT',5),
(8,1,'8',N'EXT. NILE CORNICHE - DAY','EXT','DAY',3),
(9,1,'9',N'EXT. CAIRO TOWER - DUSK','EXT','DUSK',4),
(10,1,'10',N'INT. HOSPITAL ROOM - DAY','INT','DAY',4),
(11,1,'11',N'EXT. GIZA DESERT ROAD - DAY','EXT','DAY',3),
(12,1,'12',N'EXT. GIZA DESERT ROAD - NIGHT','EXT','NIGHT',5),
(13,1,'13',N'INT. MAADI VILLA - DAY','INT','DAY',8),
(14,1,'14',N'EXT. ABDEEN PALACE - DAY','EXT','DAY',4),
(15,1,'15',N'INT. SAFE HOUSE - NIGHT','INT','NIGHT',3),
(16,1,'16',N'EXT. GARDEN CITY - DAY','EXT','DAY',4),
(17,1,'17',N'EXT. GARDEN CITY - DUSK','EXT','DUSK',4),
(18,1,'18',N'INT. COURTROOM - DAY','INT','DAY',6),
(19,1,'19',N'INT. FAMILY HOME - NIGHT','INT','NIGHT',3),
(20,1,'20',N'EXT. CAIRO SKYLINE - DAWN','EXT','DAWN',2);
SET IDENTITY_INSERT scene42.scene OFF;
SET IDENTITY_INSERT scene42.character ON;
INSERT INTO scene42.character (character_id,script_id,character_name) VALUES
(1,1,N'Adam'),(2,1,N'Laila'),(3,1,N'Karim'),(4,1,N'Mariam'),(5,1,N'Hassan'),(6,1,N'Nour'),(7,1,N'Salma'),(8,1,N'Youssef'),(9,1,N'Dalia'),(10,1,N'Farid'),(11,1,N'Omar'),(12,1,N'Hana'),(13,1,N'Mahmoud'),(14,1,N'Rania'),(15,1,N'Tarek');
SET IDENTITY_INSERT scene42.character OFF;
SET IDENTITY_INSERT scene42.actor ON;
INSERT INTO scene42.actor (actor_id,full_name) VALUES
(1,N'Omar Adel'),(2,N'Sara Khaled'),(3,N'Ahmed Nabil'),(4,N'Mona Samir'),(5,N'Khaled Amin'),(6,N'Yara Mostafa'),(7,N'Dina Ashraf'),(8,N'Youssef Ali'),(9,N'Habiba Hassan'),(10,N'Mohamed Tarek'),(11,N'Karim Hany'),(12,N'Hana Wael'),(13,N'Mahmoud Fathy'),(14,N'Rania Amr'),(15,N'Tarek Magdy');
SET IDENTITY_INSERT scene42.actor OFF;
SET IDENTITY_INSERT scene42.cast_assignment ON;
INSERT INTO scene42.cast_assignment (cast_assignment_id,character_id,actor_id,version_label) VALUES
(1,1,1,'MAIN'),(2,2,2,'MAIN'),(3,3,3,'MAIN'),(4,4,4,'MAIN'),(5,5,5,'MAIN'),(6,6,6,'MAIN'),(7,7,7,'MAIN'),(8,8,8,'MAIN'),(9,9,9,'MAIN'),(10,10,10,'MAIN'),(11,11,11,'MAIN'),(12,12,12,'MAIN'),(13,13,13,'MAIN'),(14,14,14,'MAIN'),(15,15,15,'MAIN'),(16,1,11,'YOUNG'),(17,1,5,'OLD'),(18,3,15,'DOUBLE');
SET IDENTITY_INSERT scene42.cast_assignment OFF;
INSERT INTO scene42.scene_character (scene_id,cast_assignment_id,is_speaking) VALUES
(2,1,1),(2,2,1),
(3,1,1),(3,3,1),(3,4,0),
(4,2,1),(4,3,1),(4,5,1),
(5,3,0),(5,6,1),
(6,1,1),(6,4,1),(6,7,1),
(7,16,1),(7,8,1),(7,12,0),
(8,2,1),(8,9,1),
(9,1,1),(9,10,1),
(10,17,1),(10,4,1),(10,12,1),
(11,18,0),(11,13,1),
(12,1,1),(12,18,0),(12,15,1),
(13,1,1),(13,2,1),(13,3,1),(13,7,1),(13,14,0),
(14,5,1),(14,10,1),(14,13,1),
(15,6,1),(15,11,1),
(16,2,1),(16,9,1),(16,14,1),
(17,1,1),(17,15,1),
(18,3,1),(18,10,1),(18,13,1),
(19,1,1),(19,4,1);
-- Additional edge cases identified during the GLM audit.
SET IDENTITY_INSERT scene42.actor ON;

INSERT INTO scene42.actor (actor_id, full_name)
VALUES
    (16, N'Reserve Actor'),
    (17, N'Omar Adel');

SET IDENTITY_INSERT scene42.actor OFF;
COMMIT TRANSACTION;
PRINT 'Member 2 sample data loaded successfully.';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
SELECT 'script' AS table_name, COUNT(*) AS total FROM scene42.script
UNION ALL SELECT 'scene',COUNT(*) FROM scene42.scene
UNION ALL SELECT 'character',COUNT(*) FROM scene42.character
UNION ALL SELECT 'actor',COUNT(*) FROM scene42.actor
UNION ALL SELECT 'cast_assignment',COUNT(*) FROM scene42.cast_assignment
UNION ALL SELECT 'scene_character',COUNT(*) FROM scene42.scene_character;
