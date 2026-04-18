-- ===============================================
-- GROUP CHAT DATABASE UPDATE SCRIPT
-- ===============================================

USE ChatDB;
GO

PRINT 'Starting Group Chat Database Update...';

-- 1. Create Groups table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ChatGroups')
BEGIN
    CREATE TABLE ChatGroups (
        GroupID INT IDENTITY(1,1) PRIMARY KEY,
        GroupName NVARCHAR(100) NOT NULL,
        CreatedBy INT FOREIGN KEY REFERENCES Users(UserID),
        CreatedDate DATETIME DEFAULT GETDATE()
    );
    PRINT 'Created ChatGroups table.';
END

-- 2. Create GroupMembers table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'GroupMembers')
BEGIN
    CREATE TABLE GroupMembers (
        GroupID INT FOREIGN KEY REFERENCES ChatGroups(GroupID),
        UserID INT FOREIGN KEY REFERENCES Users(UserID),
        JoinedDate DATETIME DEFAULT GETDATE(),
        PRIMARY KEY (GroupID, UserID)
    );
    PRINT 'Created GroupMembers table.';
END

-- 3. Update Messages table to support groups
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Messages') AND name = 'GroupID')
BEGIN
    -- Add GroupID column
    ALTER TABLE Messages ADD GroupID INT NULL FOREIGN KEY REFERENCES ChatGroups(GroupID);
    
    -- Make ReceiverID nullable (since group messages won't have a specific receiver)
    ALTER TABLE Messages ALTER COLUMN ReceiverID INT NULL;
    
    PRINT 'Updated Messages table to support groups.';
END

PRINT 'Group Chat Database Update Completed Successfully!';
GO
