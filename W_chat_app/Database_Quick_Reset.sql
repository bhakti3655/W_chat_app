-- ========================================
-- QUICK RESET - DELETE ALL DATA (NO BACKUP)
-- ChatDB Database - Fast Cleanup
-- ========================================
-- WARNING: This will permanently delete ALL data with NO backup!
-- ========================================

USE ChatDB;
GO

-- Delete all data
DELETE FROM Messages;
DELETE FROM OTPs;
DELETE FROM Users;

-- Reset identity columns
DBCC CHECKIDENT ('Users', RESEED, 0);
DBCC CHECKIDENT ('Messages', RESEED, 0);
DBCC CHECKIDENT ('OTPs', RESEED, 0);

-- Verify
SELECT 'Users' AS TableName, COUNT(*) AS RecordCount FROM Users
UNION ALL
SELECT 'Messages', COUNT(*) FROM Messages
UNION ALL
SELECT 'OTPs', COUNT(*) FROM OTPs;

PRINT 'All tables reset successfully!';

GO
