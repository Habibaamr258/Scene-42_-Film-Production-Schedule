-- =============================================
-- Member 5: Continuity tests (SQL Server 2022)
-- Run AFTER 02, 03, 04, 05 and all data files.
-- Every test runs inside a transaction that is rolled back.
-- Expected result is written before each test.
-- =============================================
SET NOCOUNT ON;

DECLARE @pass INT = 0, @fail INT = 0;

-- T01: unknown scene_id must be rejected. Expected: REJECTED
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO scene42.scene_item_use (scene_id, item_id, state_note) VALUES (9999, 1, N'x');
    ROLLBACK TRANSACTION; PRINT 'T01 FAIL (accepted)'; SET @fail += 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'T01 PASS (rejected)'; SET @pass += 1;
END CATCH;

-- T02: unknown item_id must be rejected. Expected: REJECTED
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO scene42.scene_item_use (scene_id, item_id, state_note) VALUES (1, 9999, N'x');
    ROLLBACK TRANSACTION; PRINT 'T02 FAIL (accepted)'; SET @fail += 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'T02 PASS (rejected)'; SET @pass += 1;
END CATCH;

-- T03: duplicate (scene_id, item_id) must be rejected. Expected: REJECTED
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO scene42.scene_item_use (scene_id, item_id, state_note) VALUES (1, 1, N'duplicate');
    ROLLBACK TRANSACTION; PRINT 'T03 FAIL (accepted)'; SET @fail += 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'T03 PASS (rejected)'; SET @pass += 1;
END CATCH;

-- T04: invalid item_type must be rejected. Expected: REJECTED
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO scene42.item (item_name, item_type) VALUES (N'Hat', 'HAT');
    ROLLBACK TRANSACTION; PRINT 'T04 FAIL (accepted)'; SET @fail += 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'T04 PASS (rejected)'; SET @pass += 1;
END CATCH;

-- T05: blank item_name must be rejected. Expected: REJECTED
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO scene42.item (item_name, item_type) VALUES (N'   ', 'PROP');
    ROLLBACK TRANSACTION; PRINT 'T05 FAIL (accepted)'; SET @fail += 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'T05 PASS (rejected)'; SET @pass += 1;
END CATCH;

-- T06: two items with the same name must be allowed. Expected: ACCEPTED
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO scene42.item (item_name, item_type) VALUES (N'Glass', 'PROP');
    ROLLBACK TRANSACTION; PRINT 'T06 PASS (accepted)'; SET @pass += 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'T06 FAIL (rejected)'; SET @fail += 1;
END CATCH;

-- T07: same item, different state in different scenes. Expected: Wristwatch has 3 distinct state notes
IF (SELECT COUNT(DISTINCT state_note) FROM scene42.scene_item_use WHERE item_id = 1) = 3
BEGIN PRINT 'T07 PASS'; SET @pass += 1; END
ELSE BEGIN PRINT 'T07 FAIL'; SET @fail += 1; END;

-- T08: data size. Expected: 18 items, 37 use rows
IF (SELECT COUNT(*) FROM scene42.item) = 18 AND (SELECT COUNT(*) FROM scene42.scene_item_use) = 37
BEGIN PRINT 'T08 PASS'; SET @pass += 1; END
ELSE BEGIN PRINT 'T08 FAIL'; SET @fail += 1; END;

-- T09: Q3 expected result (8 rows, in this order):
-- item_id: 1, 9, 15, 17, 4, 7, 10, 14
DECLARE @q3 TABLE (item_id INT, item_name NVARCHAR(120), shooting_days INT, scene_count INT, rn INT IDENTITY(1,1));
INSERT INTO @q3 (item_id, item_name, shooting_days, scene_count)
SELECT i.item_id, i.item_name,
       COUNT(DISTINCT d.shoot_date), COUNT(DISTINCT u.scene_id)
FROM scene42.item AS i
JOIN scene42.scene_item_use AS u  ON u.item_id  = i.item_id
JOIN scene42.scene_schedule AS ss ON ss.scene_id = u.scene_id
JOIN scene42.shooting_day   AS d  ON d.day_id    = ss.day_id
WHERE i.item_type = 'PROP'
GROUP BY i.item_id, i.item_name
HAVING COUNT(DISTINCT d.shoot_date) > 1
ORDER BY COUNT(DISTINCT d.shoot_date) DESC, i.item_id;

IF (SELECT COUNT(*) FROM @q3) = 8
   AND (SELECT STRING_AGG(CAST(item_id AS VARCHAR(5)), ',') WITHIN GROUP (ORDER BY rn) FROM @q3) = '1,9,15,17,4,7,10,14'
BEGIN PRINT 'T09 PASS'; SET @pass += 1; END
ELSE BEGIN PRINT 'T09 FAIL'; SET @fail += 1; END;

-- T10: items that must NOT appear in Q3. Expected: 0 rows
-- 2 (one day), 5 and 18 (unscheduled), 6 and 11 (one day), 16 (unused), costumes 3, 8, 12, 13
IF NOT EXISTS (SELECT 1 FROM @q3 WHERE item_id IN (2,3,5,6,8,11,12,13,16,18))
BEGIN PRINT 'T10 PASS'; SET @pass += 1; END
ELSE BEGIN PRINT 'T10 FAIL'; SET @fail += 1; END;

PRINT CONCAT('Passed: ', @pass, '  Failed: ', @fail);
