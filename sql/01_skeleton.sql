-- Member 6: Creates the database foundation and prepares the required schema structure.
-- Project: Scene 42 - Film Production Schedule
-- Member 6: Database Foundation

-- Create the project schema if it does not exist
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'scene42'
)
BEGIN
    EXEC('CREATE SCHEMA scene42');
END;

-- Verify schema creation
SELECT name
FROM sys.schemas
WHERE name = 'scene42';
