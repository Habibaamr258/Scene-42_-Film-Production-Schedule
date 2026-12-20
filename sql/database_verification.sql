
-- 1. Create the Scene42 database (Run only if the database does not already exist)
CREATE DATABASE Scene42;
GO

-- 2. Verify the schemas and count the tables in each schema
SELECT
    s.name AS SchemaName,
    COUNT(t.object_id) AS TablesCount
FROM sys.schemas s
LEFT JOIN sys.tables t
    ON s.schema_id = t.schema_id
GROUP BY s.name
ORDER BY s.name;
GO

-- 3. List all tables and their corresponding schemas
SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;
GO

-- 4. Verify the foreign key constraints defined in the database
SELECT
    OBJECT_SCHEMA_NAME(parent_object_id) AS SchemaName,
    OBJECT_NAME(parent_object_id) AS TableName,
    name AS ForeignKeyName
FROM sys.foreign_keys
ORDER BY SchemaName, TableName;
GO

-- 5. Count the number of rows in each table in the Scene42 schema
SELECT
    s.name AS SchemaName,
    t.name AS TableName,
    SUM(p.rows) AS RowsCount
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE s.name = 'scene42'
  AND p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY t.name;
GO
