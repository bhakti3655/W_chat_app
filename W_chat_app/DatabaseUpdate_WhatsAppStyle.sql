-- ========================================
-- WhatsApp-Style Chat Application Database Update
-- Database: ChatDB
-- Updated Schema for Mobile + OTP Login
-- ========================================

USE ChatDB;
GO

-- ========================================
-- Step 1: Modify Users Table
-- ========================================

-- Check if Password column exists and drop it
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
           WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'Password')
BEGIN
    ALTER TABLE Users DROP COLUMN Password;
    PRINT '? Password column removed from Users table';
END

-- Check if Email column exists and drop it
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
           WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'Email')
BEGIN
    ALTER TABLE Users DROP COLUMN Email;
    PRINT '? Email column removed from Users table';
END

-- Add DeviceID column if it doesn't exist (for session management)
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
               WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'DeviceID')
BEGIN
    ALTER TABLE Users ADD DeviceID NVARCHAR(100) NULL;
    PRINT '? DeviceID column added to Users table';
END

-- Add LastLoginDate column if it doesn't exist
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS 
               WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'LastLoginDate')
BEGIN
    ALTER TABLE Users ADD LastLoginDate DATETIME NULL;
    PRINT '? LastLoginDate column added to Users table';
END

-- Make Phone column unique if not already
IF NOT EXISTS (SELECT * FROM sys.indexes 
               WHERE name = 'UQ_Users_Phone' AND object_id = OBJECT_ID('Users'))
BEGIN
    ALTER TABLE Users ADD CONSTRAINT UQ_Users_Phone UNIQUE(Phone);
    PRINT '? Unique constraint added to Phone column';
END
GO

-- ========================================
-- Step 2: Update OTPs Table
-- ========================================

-- Drop existing OTPs table and recreate with better structure
IF OBJECT_ID('OTPs', 'U') IS NOT NULL
BEGIN
    DROP TABLE OTPs;
    PRINT '? Old OTPs table dropped';
END
GO

CREATE TABLE OTPs (
    OTPID INT IDENTITY(1,1) PRIMARY KEY,
    Phone NVARCHAR(20) NOT NULL,
    Username NVARCHAR(50) NULL,
    OTP NVARCHAR(10) NOT NULL,
    CreatedDate DATETIME DEFAULT GETDATE(),
    ExpiresAt DATETIME DEFAULT DATEADD(MINUTE, 5, GETDATE()),
    IsUsed BIT DEFAULT 0,
    IsVerified BIT DEFAULT 0,
    INDEX IX_OTPs_Phone (Phone),
    INDEX IX_OTPs_ExpiresAt (ExpiresAt)
);
PRINT '? New OTPs table created';
GO

-- ========================================
-- Step 3: Clear and Update Sample Data
-- ========================================

-- Clear existing users (be careful in production!)
DELETE FROM Messages;
DELETE FROM Users;
PRINT '? Existing data cleared';
GO

-- Insert sample users (without password)
INSERT INTO Users (Username, Phone, IsActive, CreatedDate, LastLoginDate)
VALUES 
    ('Alice', '1234567890', 1, GETDATE(), GETDATE()),
    ('Bob', '9876543210', 1, GETDATE(), GETDATE()),
    ('Charlie', '5551234567', 1, GETDATE(), NULL),
    ('David', '5559876543', 1, GETDATE(), NULL);
GO

PRINT '? Sample users created (4 users)';

-- ========================================
-- Step 4: Create/Update Stored Procedures
-- ========================================

-- Procedure to check if user exists by phone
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
PRINT '? Stored procedure sp_CheckUserExists created';
GO

-- Procedure to create/send OTP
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
    
    SELECT SCOPE_IDENTITY() AS OTPID;
END
GO
PRINT '? Stored procedure sp_CreateOTP created';
GO

-- Procedure to verify OTP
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
    
    -- Check if OTP is valid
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
        -- Mark OTP as used and verified
        UPDATE OTPs SET IsUsed = 1, IsVerified = 1 WHERE OTPID = @OTPID;
        
        SELECT 1 AS IsValid, @Username AS Username;
    END
    ELSE
    BEGIN
        SELECT 0 AS IsValid, NULL AS Username;
    END
END
GO
PRINT '? Stored procedure sp_VerifyOTP created';
GO

-- Procedure to register or login user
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
    
    -- Check if user exists
    SELECT @UserID = UserID FROM Users WHERE Phone = @Phone;
    
    IF @UserID IS NULL
    BEGIN
        -- First time user - Register
        INSERT INTO Users (Username, Phone, LastLoginDate)
        VALUES (@Username, @Phone, GETDATE());
        
        SET @UserID = SCOPE_IDENTITY();
        
        SELECT @UserID AS UserID, 1 AS IsNewUser, @Username AS Username;
    END
    ELSE
    BEGIN
        -- Existing user - Update last login
        UPDATE Users 
        SET LastLoginDate = GETDATE(),
            Username = @Username  -- Update username if changed
        WHERE UserID = @UserID;
        
        SELECT @UserID AS UserID, 0 AS IsNewUser, @Username AS Username;
    END
END
GO
PRINT '? Stored procedure sp_RegisterOrLoginUser created';
GO

-- ========================================
-- Step 5: Verification
-- ========================================

PRINT '';
PRINT '========================================';
PRINT 'DATABASE UPDATE VERIFICATION';
PRINT '========================================';

-- Check Users table structure
SELECT 
    COLUMN_NAME, 
    DATA_TYPE, 
    IS_NULLABLE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Users'
ORDER BY ORDINAL_POSITION;

PRINT '';
PRINT 'Sample Users:';
SELECT UserID, Username, Phone, LastLoginDate, IsActive FROM Users;

PRINT '';
PRINT '========================================';
PRINT '? DATABASE UPDATE COMPLETED SUCCESSFULLY!';
PRINT '========================================';
PRINT '';
PRINT 'Updated Schema:';
PRINT '  - Users table: Removed Password and Email columns';
PRINT '  - Users table: Added DeviceID and LastLoginDate';
PRINT '  - OTPs table: Recreated with new structure';
PRINT '  - Stored Procedures: Created 4 new procedures';
PRINT '';
PRINT 'Sample Users (Phone Numbers):';
PRINT '  - Alice: 1234567890';
PRINT '  - Bob: 9876543210';
PRINT '  - Charlie: 5551234567';
PRINT '  - David: 5559876543';
PRINT '';
PRINT 'Default OTP: 1234 (for all verifications)';
PRINT '';
GO
