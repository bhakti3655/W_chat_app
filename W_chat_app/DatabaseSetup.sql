-- WhatsApp Chat Application Database Setup Script
-- Run this script in SQL Server Management Studio or Visual Studio SQL Server Object Explorer
-- Database: ChatDB

-- Create Database (if not exists)
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'ChatDB')
BEGIN
    CREATE DATABASE ChatDB;
END
GO

USE ChatDB;
GO

-- Create Users Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
BEGIN
    CREATE TABLE Users (
        UserID INT IDENTITY(1,1) PRIMARY KEY,
        Username NVARCHAR(50) UNIQUE NOT NULL,
        Password NVARCHAR(100) NOT NULL,
        Email NVARCHAR(100),
        Phone NVARCHAR(20),
        IsActive BIT DEFAULT 1,
        CreatedDate DATETIME DEFAULT GETDATE()
    );
    PRINT 'Users table created successfully';
END
ELSE
BEGIN
    PRINT 'Users table already exists';
END
GO

-- Create OTPs Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'OTPs')
BEGIN
    CREATE TABLE OTPs (
        OTPID INT IDENTITY(1,1) PRIMARY KEY,
        Phone NVARCHAR(20),
        OTP NVARCHAR(10) DEFAULT '1234',
        Expires DATETIME DEFAULT DATEADD(MINUTE, 5, GETDATE()),
        IsUsed BIT DEFAULT 0
    );
    PRINT 'OTPs table created successfully';
END
ELSE
BEGIN
    PRINT 'OTPs table already exists';
END
GO

-- Create Messages Table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Messages')
BEGIN
    CREATE TABLE Messages (
        MessageID INT IDENTITY(1,1) PRIMARY KEY,
        SenderID INT NOT NULL,
        ReceiverID INT NOT NULL,
        MessageText NVARCHAR(500),
        Timestamp DATETIME DEFAULT GETDATE(),
        IsRead BIT DEFAULT 0,
        CONSTRAINT FK_Messages_Sender FOREIGN KEY (SenderID) REFERENCES Users(UserID),
        CONSTRAINT FK_Messages_Receiver FOREIGN KEY (ReceiverID) REFERENCES Users(UserID)
    );
    PRINT 'Messages table created successfully';
END
ELSE
BEGIN
    PRINT 'Messages table already exists';
END
GO

-- Insert Sample Users for Testing (Optional)
IF NOT EXISTS (SELECT * FROM Users WHERE Username = 'testuser1')
BEGIN
    INSERT INTO Users (Username, Password, Phone, Email) 
    VALUES ('testuser1', 'password123', '1234567890', 'test1@example.com');
    PRINT 'Sample user1 created';
END
GO

IF NOT EXISTS (SELECT * FROM Users WHERE Username = 'testuser2')
BEGIN
    INSERT INTO Users (Username, Password, Phone, Email) 
    VALUES ('testuser2', 'password123', '0987654321', 'test2@example.com');
    PRINT 'Sample user2 created';
END
GO

PRINT 'Database setup completed successfully!';
PRINT 'You can now run the application.';
