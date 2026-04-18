-- ========================================
-- Database Update Script for WhatsApp Chat
-- Updated: Registration + Login System
-- ========================================

USE ChatDB;
GO

-- ========================================
-- Verify Users Table Structure
-- ========================================
PRINT 'Checking Users table structure...';

-- Ensure Users table has all required columns
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
               WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'LastLoginDate')
BEGIN
    ALTER TABLE Users ADD LastLoginDate DATETIME NULL;
    PRINT '? Added LastLoginDate column to Users table';
END
ELSE
BEGIN
    PRINT '? LastLoginDate column already exists';
END

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
               WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'DeviceID')
BEGIN
    ALTER TABLE Users ADD DeviceID NVARCHAR(100) NULL;
    PRINT '? Added DeviceID column to Users table';
END
ELSE
BEGIN
    PRINT '? DeviceID column already exists';
END

-- Ensure Phone column is unique
IF NOT EXISTS (SELECT * FROM sys.indexes 
               WHERE name = 'UQ_Users_Phone' AND object_id = OBJECT_ID('Users'))
BEGIN
    -- First check if there are any duplicate phone numbers
    IF EXISTS (SELECT Phone FROM Users GROUP BY Phone HAVING COUNT(*) > 1)
    BEGIN
        PRINT '?? WARNING: Duplicate phone numbers found. Please clean up duplicates first.';
        PRINT 'Run this query to see duplicates:';
        PRINT 'SELECT Phone, COUNT(*) as Count FROM Users GROUP BY Phone HAVING COUNT(*) > 1';
    END
    ELSE
    BEGIN
        ALTER TABLE Users ADD CONSTRAINT UQ_Users_Phone UNIQUE(Phone);
        PRINT '? Added unique constraint to Phone column';
    END
END
ELSE
BEGIN
    PRINT '? Phone column unique constraint already exists';
END

GO

-- ========================================
-- Verify OTPs Table Structure
-- ========================================
PRINT '';
PRINT 'Checking OTPs table structure...';

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'OTPs')
BEGIN
    CREATE TABLE OTPs (
        OTPID INT IDENTITY(1,1) PRIMARY KEY,
        Phone NVARCHAR(20) NOT NULL,
        Username NVARCHAR(50) NULL,
        OTP NVARCHAR(10) NOT NULL DEFAULT '1234',
        CreatedDate DATETIME DEFAULT GETDATE(),
        ExpiresAt DATETIME DEFAULT DATEADD(MINUTE, 5, GETDATE()),
        IsUsed BIT DEFAULT 0,
        IsVerified BIT DEFAULT 0,
        INDEX IX_OTPs_Phone (Phone),
        INDEX IX_OTPs_ExpiresAt (ExpiresAt)
    );
    PRINT '? Created OTPs table';
END
ELSE
BEGIN
    -- Check if OTPs table has all required columns
    IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
                   WHERE TABLE_NAME = 'OTPs' AND COLUMN_NAME = 'Username')
    BEGIN
        ALTER TABLE OTPs ADD Username NVARCHAR(50) NULL;
        PRINT '? Added Username column to OTPs table';
    END
    
    IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
                   WHERE TABLE_NAME = 'OTPs' AND COLUMN_NAME = 'ExpiresAt')
    BEGIN
        ALTER TABLE OTPs ADD ExpiresAt DATETIME DEFAULT DATEADD(MINUTE, 5, GETDATE());
        PRINT '? Added ExpiresAt column to OTPs table';
    END
    
    IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
                   WHERE TABLE_NAME = 'OTPs' AND COLUMN_NAME = 'IsVerified')
    BEGIN
        ALTER TABLE OTPs ADD IsVerified BIT DEFAULT 0;
        PRINT '? Added IsVerified column to OTPs table';
    END
    
    PRINT '? OTPs table structure verified';
END

GO

-- ========================================
-- Clean up old/expired OTPs
-- ========================================
PRINT '';
PRINT 'Cleaning up old OTPs...';

DELETE FROM OTPs WHERE ExpiresAt < DATEADD(DAY, -1, GETDATE());
PRINT '? Removed expired OTPs older than 1 day';

GO

-- ========================================
-- Verify Messages Table
-- ========================================
PRINT '';
PRINT 'Checking Messages table structure...';

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Messages')
BEGIN
    CREATE TABLE Messages (
        MessageID INT IDENTITY(1,1) PRIMARY KEY,
        SenderID INT NOT NULL,
        ReceiverID INT NOT NULL,
        MessageText NVARCHAR(500) NOT NULL,
        Timestamp DATETIME DEFAULT GETDATE(),
        IsRead BIT DEFAULT 0,
        CONSTRAINT FK_Messages_Sender FOREIGN KEY (SenderID) REFERENCES Users(UserID) ON DELETE NO ACTION,
        CONSTRAINT FK_Messages_Receiver FOREIGN KEY (ReceiverID) REFERENCES Users(UserID) ON DELETE NO ACTION,
        CONSTRAINT CK_Messages_DifferentUsers CHECK (SenderID != ReceiverID)
    );
    
    CREATE INDEX IX_Messages_SenderReceiver ON Messages(SenderID, ReceiverID);
    CREATE INDEX IX_Messages_Timestamp ON Messages(Timestamp DESC);
    
    PRINT '? Created Messages table with indexes';
END
ELSE
BEGIN
    PRINT '? Messages table already exists';
END

GO

-- ========================================
-- Update Sample Users (If needed)
-- ========================================
PRINT '';
PRINT 'Checking sample users...';

-- Update existing users to have LastLoginDate if they don't
UPDATE Users 
SET LastLoginDate = GETDATE() 
WHERE LastLoginDate IS NULL 
  AND UserID IN (SELECT TOP 4 UserID FROM Users ORDER BY UserID);

PRINT '? Updated sample users with LastLoginDate';

-- Display current users
PRINT '';
PRINT 'Current Users in Database:';
SELECT 
    UserID,
    Username,
    Phone,
    IsActive,
    LastLoginDate,
    CreatedDate
FROM Users
ORDER BY UserID;

GO

-- ========================================
-- Create/Update Stored Procedures
-- ========================================
PRINT '';
PRINT 'Creating/Updating stored procedures...';

-- Procedure: Check if user exists
IF OBJECT_ID('sp_CheckUserExists', 'P') IS NOT NULL
    DROP PROCEDURE sp_CheckUserExists;
GO

CREATE PROCEDURE sp_CheckUserExists
    @Phone NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        UserID,
        Username,
        Phone,
        LastLoginDate,
        CASE 
            WHEN LastLoginDate IS NULL THEN 0 
            ELSE 1 
        END AS HasLoggedInBefore
    FROM Users
    WHERE Phone = @Phone AND IsActive = 1;
END
GO
PRINT '? Created sp_CheckUserExists';

-- Procedure: Create OTP
IF OBJECT_ID('sp_CreateOTP', 'P') IS NOT NULL
    DROP PROCEDURE sp_CreateOTP;
GO

CREATE PROCEDURE sp_CreateOTP
    @Phone NVARCHAR(20),
    @Username NVARCHAR(50) = NULL,
    @OTP NVARCHAR(10) = '1234'
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Mark old OTPs as used
    UPDATE OTPs SET IsUsed = 1 WHERE Phone = @Phone AND IsUsed = 0;
    
    -- Insert new OTP
    INSERT INTO OTPs (Phone, Username, OTP, ExpiresAt)
    VALUES (@Phone, @Username, @OTP, DATEADD(MINUTE, 5, GETDATE()));
    
    SELECT SCOPE_IDENTITY() AS OTPID, @OTP AS OTP;
END
GO
PRINT '? Created sp_CreateOTP';

-- Procedure: Verify OTP
IF OBJECT_ID('sp_VerifyOTP', 'P') IS NOT NULL
    DROP PROCEDURE sp_VerifyOTP;
GO

CREATE PROCEDURE sp_VerifyOTP
    @Phone NVARCHAR(20),
    @OTP NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @IsValid BIT = 0;
    DECLARE @OTPID INT;
    DECLARE @Username NVARCHAR(50);
    
    SELECT TOP 1 
        @IsValid = 1,
        @OTPID = OTPID,
        @Username = Username
    FROM OTPs
    WHERE Phone = @Phone 
      AND OTP = @OTP 
      AND IsUsed = 0 
      AND ExpiresAt > GETDATE()
    ORDER BY OTPID DESC;
    
    IF @IsValid = 1
    BEGIN
        UPDATE OTPs SET IsUsed = 1, IsVerified = 1 WHERE OTPID = @OTPID;
        SELECT 1 AS IsValid, @Username AS Username;
    END
    ELSE
    BEGIN
        SELECT 0 AS IsValid, NULL AS Username;
    END
END
GO
PRINT '? Created sp_VerifyOTP';

-- Procedure: Register or Login User
IF OBJECT_ID('sp_RegisterOrLoginUser', 'P') IS NOT NULL
    DROP PROCEDURE sp_RegisterOrLoginUser;
GO

CREATE PROCEDURE sp_RegisterOrLoginUser
    @Phone NVARCHAR(20),
    @Username NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @UserID INT;
    
    SELECT @UserID = UserID FROM Users WHERE Phone = @Phone;
    
    IF @UserID IS NULL
    BEGIN
        -- New user - Register
        INSERT INTO Users (Username, Phone, LastLoginDate, CreatedDate)
        VALUES (@Username, @Phone, GETDATE(), GETDATE());
        
        SET @UserID = SCOPE_IDENTITY();
        
        SELECT @UserID AS UserID, 1 AS IsNewUser, @Username AS Username;
    END
    ELSE
    BEGIN
        -- Existing user - Update last login
        UPDATE Users 
        SET LastLoginDate = GETDATE(),
            Username = @Username
        WHERE UserID = @UserID;
        
        SELECT @UserID AS UserID, 0 AS IsNewUser, @Username AS Username;
    END
END
GO
PRINT '? Created sp_RegisterOrLoginUser';

GO

-- ========================================
-- Statistics and Summary
-- ========================================
PRINT '';
PRINT '========================================';
PRINT 'DATABASE UPDATE COMPLETED SUCCESSFULLY!';
PRINT '========================================';
PRINT '';

-- Table counts
DECLARE @UserCount INT, @MessageCount INT, @OTPCount INT;
SELECT @UserCount = COUNT(*) FROM Users WHERE IsActive = 1;
SELECT @MessageCount = COUNT(*) FROM Messages;
SELECT @OTPCount = COUNT(*) FROM OTPs WHERE IsUsed = 0;

PRINT 'Database Statistics:';
PRINT '  Active Users: ' + CAST(@UserCount AS NVARCHAR(10));
PRINT '  Total Messages: ' + CAST(@MessageCount AS NVARCHAR(10));
PRINT '  Active OTPs: ' + CAST(@OTPCount AS NVARCHAR(10));
PRINT '';

PRINT 'Features Enabled:';
PRINT '  ? User Registration (Phone + Username)';
PRINT '  ? OTP Verification (Default: 1234)';
PRINT '  ? User Login (Existing users)';
PRINT '  ? Chat with registered users only';
PRINT '  ? First-time login requires OTP';
PRINT '  ? Returning users: Direct login';
PRINT '';

PRINT 'Sample Test Users:';
SELECT TOP 5
    Username,
    Phone,
    CASE WHEN LastLoginDate IS NULL THEN 'New (Needs OTP)' ELSE 'Returning (Direct Login)' END AS Status
FROM Users
WHERE IsActive = 1
ORDER BY UserID;

PRINT '';
PRINT 'Default OTP for all verifications: 1234';
PRINT '';
PRINT 'All database updates completed successfully!';
PRINT '========================================';

GO
