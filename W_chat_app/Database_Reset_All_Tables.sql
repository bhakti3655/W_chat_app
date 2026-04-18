-- ========================================
-- RESET ALL TABLES - DELETE ALL DATA
-- ChatDB Database Cleanup Script
-- ========================================
-- WARNING: This will permanently delete ALL data!
-- ========================================

USE ChatDB;
GO

PRINT '========================================';
PRINT 'Starting Database Reset...';
PRINT '========================================';
PRINT '';

-- ========================================
-- Step 1: Backup Current Data (Optional)
-- ========================================
PRINT 'Creating backup tables...';

-- Backup Users (optional - comment out if not needed)
IF OBJECT_ID('Users_Backup', 'U') IS NOT NULL
    DROP TABLE Users_Backup;
SELECT * INTO Users_Backup FROM Users;
PRINT '? Users backed up: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records';

-- Backup Messages (optional - comment out if not needed)
IF OBJECT_ID('Messages_Backup', 'U') IS NOT NULL
    DROP TABLE Messages_Backup;
SELECT * INTO Messages_Backup FROM Messages;
PRINT '? Messages backed up: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records';

-- Backup OTPs (optional - comment out if not needed)
IF OBJECT_ID('OTPs_Backup', 'U') IS NOT NULL
    DROP TABLE OTPs_Backup;
SELECT * INTO OTPs_Backup FROM OTPs;
PRINT '? OTPs backed up: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records';

PRINT '';

-- ========================================
-- Step 2: Delete All Data
-- ========================================
BEGIN TRANSACTION;

PRINT 'Deleting all data from tables...';
PRINT '';

-- Delete Messages (foreign key dependencies)
DELETE FROM Messages;
PRINT '? Messages deleted: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records';

-- Delete OTPs
DELETE FROM OTPs;
PRINT '? OTPs deleted: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records';

-- Delete Users
DELETE FROM Users;
PRINT '? Users deleted: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' records';

PRINT '';

-- ========================================
-- Step 3: Reset Identity Columns
-- ========================================
PRINT 'Resetting identity columns...';

DBCC CHECKIDENT ('Users', RESEED, 0);
PRINT '? Users identity reset to 0';

DBCC CHECKIDENT ('Messages', RESEED, 0);
PRINT '? Messages identity reset to 0';

DBCC CHECKIDENT ('OTPs', RESEED, 0);
PRINT '? OTPs identity reset to 0';

PRINT '';

-- ========================================
-- Step 4: Verify All Tables Are Empty
-- ========================================
PRINT 'Verifying tables are empty...';
PRINT '';

DECLARE @UserCount INT, @MessageCount INT, @OTPCount INT;

SELECT @UserCount = COUNT(*) FROM Users;
SELECT @MessageCount = COUNT(*) FROM Messages;
SELECT @OTPCount = COUNT(*) FROM OTPs;

PRINT 'Current Record Counts:';
PRINT '  Users: ' + CAST(@UserCount AS VARCHAR);
PRINT '  Messages: ' + CAST(@MessageCount AS VARCHAR);
PRINT '  OTPs: ' + CAST(@OTPCount AS VARCHAR);
PRINT '';

-- Check if all tables are empty
IF @UserCount = 0 AND @MessageCount = 0 AND @OTPCount = 0
BEGIN
    PRINT '? All tables successfully emptied!';
    COMMIT;
    PRINT '? Transaction committed';
END
ELSE
BEGIN
    PRINT '? ERROR: Some tables still have data!';
    ROLLBACK;
    PRINT '? Transaction rolled back';
END

PRINT '';

-- ========================================
-- Step 5: Display Table Structures
-- ========================================
PRINT 'Table structures remain intact:';
PRINT '';

PRINT 'Users Table:';
SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Users'
ORDER BY ORDINAL_POSITION;

PRINT '';
PRINT 'Messages Table:';
SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Messages'
ORDER BY ORDINAL_POSITION;

PRINT '';
PRINT 'OTPs Table:';
SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'OTPs'
ORDER BY ORDINAL_POSITION;

PRINT '';
PRINT '========================================';
PRINT 'Database Reset Complete!';
PRINT '========================================';
PRINT '';
PRINT 'Summary:';
PRINT '  ? All data deleted';
PRINT '  ? Identity columns reset';
PRINT '  ? Table structures intact';
PRINT '  ? Ready for fresh data';
PRINT '';
PRINT 'Backup tables created (if enabled):';
PRINT '  - Users_Backup';
PRINT '  - Messages_Backup';
PRINT '  - OTPs_Backup';
PRINT '';
PRINT 'To restore backups (if needed):';
PRINT '  INSERT INTO Users SELECT * FROM Users_Backup;';
PRINT '  INSERT INTO Messages SELECT * FROM Messages_Backup;';
PRINT '  INSERT INTO OTPs SELECT * FROM OTPs_Backup;';
PRINT '';
PRINT 'To drop backup tables:';
PRINT '  DROP TABLE Users_Backup;';
PRINT '  DROP TABLE Messages_Backup;';
PRINT '  DROP TABLE OTPs_Backup;';
PRINT '';

GO
