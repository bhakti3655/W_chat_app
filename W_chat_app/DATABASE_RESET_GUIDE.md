# ??? Database Reset Guide - Delete All Users & Data

## ?? **CRITICAL WARNING**
**This will permanently delete ALL data from your database!**
- All users will be deleted
- All messages will be deleted
- All OTPs will be deleted
- Identity columns will be reset

---

## ?? SQL Scripts Created

### 1. **Database_Reset_All_Tables.sql** (Recommended)
**Full Reset with Backup**
- ? Creates backup tables before deletion
- ? Deletes all data
- ? Resets identity columns
- ? Verifies deletion
- ? Shows table structures
- ? Provides rollback option

**Use this if:** You want to be safe and keep a backup

### 2. **Database_Quick_Reset.sql**
**Fast Reset (No Backup)**
- ? Deletes all data immediately
- ? Resets identity columns
- ? Verifies deletion
- ? No backup created

**Use this if:** You're 100% sure and want quick reset

---

## ?? How to Execute

### Method 1: SQL Server Management Studio (SSMS)
```
1. Open SSMS
2. Connect to (localdb)\MSSQLLocalDB
3. Open Database_Reset_All_Tables.sql
4. Press F5 to execute
5. Check Messages tab for results
```

### Method 2: Visual Studio
```
1. View ? SQL Server Object Explorer
2. Expand (localdb)\MSSQLLocalDB ? Databases ? ChatDB
3. Right-click ChatDB ? New Query
4. Paste script content
5. Execute (Ctrl+Shift+E)
```

---

## ?? What Each Script Does

### Complete Reset Script (Database_Reset_All_Tables.sql)

**Step 1: Backup (Optional)**
```sql
SELECT * INTO Users_Backup FROM Users;
SELECT * INTO Messages_Backup FROM Messages;
SELECT * INTO OTPs_Backup FROM OTPs;
```

**Step 2: Delete All Data**
```sql
DELETE FROM Messages;  -- Delete messages first (foreign keys)
DELETE FROM OTPs;      -- Delete OTPs
DELETE FROM Users;     -- Delete all users
```

**Step 3: Reset Identity**
```sql
DBCC CHECKIDENT ('Users', RESEED, 0);
DBCC CHECKIDENT ('Messages', RESEED, 0);
DBCC CHECKIDENT ('OTPs', RESEED, 0);
```

**Step 4: Verify**
```sql
SELECT COUNT(*) FROM Users;    -- Should be 0
SELECT COUNT(*) FROM Messages; -- Should be 0
SELECT COUNT(*) FROM OTPs;     -- Should be 0
```

---

## ?? Quick One-Line Commands

### Delete Everything (No Backup)
```sql
DELETE FROM Messages; DELETE FROM OTPs; DELETE FROM Users;
```

### Reset Identity Columns
```sql
DBCC CHECKIDENT ('Users', RESEED, 0);
DBCC CHECKIDENT ('Messages', RESEED, 0);
DBCC CHECKIDENT ('OTPs', RESEED, 0);
```

### Verify Empty
```sql
SELECT COUNT(*) AS Users FROM Users;
SELECT COUNT(*) AS Messages FROM Messages;
SELECT COUNT(*) AS OTPs FROM OTPs;
```

---

## ?? Before and After

### Before Reset:
```
Users Table:
UserID | Username      | Phone        | IsActive | CreatedDate
-------|---------------|--------------|----------|-------------
10     | bhakti        | 1234567890   | True     | 2026-02-12
11     | Bob           | 9876543210   | True     | 2026-02-12
12     | Charlie       | 5551234567   | True     | 2026-02-12
13     | David         | 5559876543   | True     | 2026-02-12
14     | chinnnu       | 7410852963   | True     | 2026-02-12
15     | BHAKTI NAROLA | 8200035660   | True     | 2026-02-13
16     | param         | 1478523690   | True     | 2026-02-15
```

### After Reset:
```
Users Table:
UserID | Username | Phone | IsActive | CreatedDate
-------|----------|-------|----------|-------------
(empty - no records)

Next UserID will be: 1 (identity reset)
```

---

## ?? Restore from Backup (If Needed)

If you used the full reset script with backup:

```sql
-- Restore Users
INSERT INTO Users (Username, Phone, IsActive, CreatedDate, LastLoginDate)
SELECT Username, Phone, IsActive, CreatedDate, LastLoginDate
FROM Users_Backup;

-- Restore Messages
SET IDENTITY_INSERT Messages ON;
INSERT INTO Messages (MessageID, SenderID, ReceiverID, MessageText, Timestamp, IsRead)
SELECT MessageID, SenderID, ReceiverID, MessageText, Timestamp, IsRead
FROM Messages_Backup;
SET IDENTITY_INSERT Messages OFF;

-- Restore OTPs
SET IDENTITY_INSERT OTPs ON;
INSERT INTO OTPs (OTPID, Phone, Username, OTP, CreatedDate, ExpiresAt, IsUsed, IsVerified)
SELECT OTPID, Phone, Username, OTP, CreatedDate, ExpiresAt, IsUsed, IsVerified
FROM OTPs_Backup;
SET IDENTITY_INSERT OTPs OFF;

-- Verify restoration
SELECT COUNT(*) AS Users FROM Users;
SELECT COUNT(*) AS Messages FROM Messages;
SELECT COUNT(*) AS OTPs FROM OTPs;
```

---

## ??? Drop Backup Tables

After successful reset and verification:

```sql
DROP TABLE IF EXISTS Users_Backup;
DROP TABLE IF EXISTS Messages_Backup;
DROP TABLE IF EXISTS OTPs_Backup;
```

---

## ? Verification Checklist

After running the reset script:

- [ ] All users deleted (Users table empty)
- [ ] All messages deleted (Messages table empty)
- [ ] All OTPs deleted (OTPs table empty)
- [ ] Identity columns reset to 0
- [ ] No errors in execution
- [ ] Backup tables created (if using full script)
- [ ] Application can still connect to database
- [ ] Tables structures intact

---

## ?? Test After Reset

### Test 1: Register New User
```
1. Go to Register.aspx
2. Enter: Name: TestUser, Phone: 1111111111
3. Verify OTP: 1234
4. User should get ID = 1
```

### Test 2: Check Database
```sql
SELECT * FROM Users;
-- Should show: UserID = 1, Username = TestUser
```

### Test 3: Send Message
```
1. Login as TestUser
2. Register another user
3. Send message
4. Message should get ID = 1
```

---

## ?? Alternative Methods

### Method 1: TRUNCATE (Faster but has constraints)
```sql
-- Cannot use TRUNCATE on Users due to foreign keys
-- But can use on others:
TRUNCATE TABLE OTPs;
DELETE FROM Messages;  -- Or TRUNCATE if no foreign keys
DELETE FROM Users;
DBCC CHECKIDENT ('Users', RESEED, 0);
```

### Method 2: Drop and Recreate Tables (Nuclear Option)
```sql
-- Not recommended - loses table structure
DROP TABLE Messages;
DROP TABLE OTPs;
DROP TABLE Users;
-- Then run table creation scripts
```

### Method 3: Soft Delete (Keep Data)
```sql
-- Just mark as inactive instead of deleting
UPDATE Users SET IsActive = 0;
UPDATE Messages SET IsRead = 1;  -- Mark all as read
-- Data preserved but appears deleted
```

---

## ?? Recommended Approach

**For Development/Testing:**
1. Use **Database_Reset_All_Tables.sql** first time (with backup)
2. Verify everything works
3. Use **Database_Quick_Reset.sql** for subsequent resets

**For Production:**
?? **NEVER delete all users in production!**
- Use soft delete (IsActive = 0)
- Archive old data instead
- Keep audit trail

---

## ?? Troubleshooting

### Error: "DELETE statement conflicted with REFERENCE constraint"
**Solution:** Delete in this order:
1. Messages (child table)
2. OTPs (no dependencies)
3. Users (parent table)

### Error: "Cannot truncate table because it is referenced by a FOREIGN KEY"
**Solution:** Use DELETE instead of TRUNCATE for tables with foreign keys

### Error: "DBCC CHECKIDENT failed"
**Solution:** Make sure table exists and is empty first

---

## ?? Performance Notes

### Execution Time:
```
Small Database (< 1000 records):  < 1 second
Medium Database (< 10000 records): 1-5 seconds
Large Database (> 10000 records):  5-30 seconds
```

### Disk Space:
```
Backup tables will temporarily double database size
Drop backups after verification to reclaim space
```

---

## ? Summary

**What You Get:**
- ? Clean database with no users
- ? All tables empty and reset
- ? Identity columns starting from 1
- ? Table structures intact
- ? Optional backup for safety
- ? Full verification

**Two Scripts:**
1. **Database_Reset_All_Tables.sql** - Full reset with backup (Recommended)
2. **Database_Quick_Reset.sql** - Fast reset without backup

**Execute in:**
- SQL Server Management Studio
- Visual Studio SQL Server Object Explorer
- Azure Data Studio
- Command line (sqlcmd)

---

## ?? Result

After running the script:
- Database is completely empty
- Ready for fresh data
- Next user will get ID = 1
- Next message will get ID = 1
- Application will work normally

**Your database is now reset and ready!** ????
