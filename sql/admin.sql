/* ============================================================================
   E-Learning Platform - Security Administration & Backup
   Creates least-privilege logins and database users, verifies permissions,
   and creates a checksum-verified database backup.

   Required sqlcmd variables:
     content_admin_password   Password for the content_admin login
     analytics_view_password  Password for the analytics_view login
     backup_file              Destination path for the .bak file

   Example:
     sqlcmd -S .\SQLEXPRESS -E -I -b -i admin.sql -v content_admin_password="<pw1>" analytics_view_password="<pw2>" backup_file="C:\Backups\elearning_db.bak"
   ============================================================================ */

-- 1. Server logins
USE master;
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'content_admin')
    CREATE LOGIN content_admin  WITH PASSWORD = N'$(content_admin_password)',  CHECK_POLICY = ON;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'analytics_view')
    CREATE LOGIN analytics_view WITH PASSWORD = N'$(analytics_view_password)', CHECK_POLICY = ON;
GO

USE elearning_db;
GO

-- 2. Database users
IF DATABASE_PRINCIPAL_ID(N'content_admin') IS NULL
    CREATE USER content_admin  FOR LOGIN content_admin;

IF DATABASE_PRINCIPAL_ID(N'analytics_view') IS NULL
    CREATE USER analytics_view FOR LOGIN analytics_view;
GO

-- 3. Permissions (least privilege)
-- content_admin: read/write data, manage schema, execute procedures
ALTER ROLE db_datareader ADD MEMBER content_admin;
ALTER ROLE db_datawriter ADD MEMBER content_admin;
ALTER ROLE db_ddladmin   ADD MEMBER content_admin;
GRANT EXECUTE ON SCHEMA::dbo TO content_admin;

-- analytics_view: read-only access, excluding instructor bank details
GRANT SELECT ON SCHEMA::dbo TO analytics_view;
DENY  SELECT ON OBJECT::dbo.instructor (bank_account) TO analytics_view;
GO

-- 4. Verify least-privilege boundaries for analytics_view
DECLARE @update_denied BIT = 0;
DECLARE @bank_denied   BIT = 0;

EXECUTE AS USER = 'analytics_view';

SELECT TOP (3) course_code, title FROM dbo.course;

BEGIN TRY
    EXEC (N'UPDATE dbo.course SET title = title WHERE 1 = 0;');
END TRY
BEGIN CATCH
    SET @update_denied = 1;
    PRINT 'OK: UPDATE denied - ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    EXEC (N'SELECT bank_account FROM dbo.instructor;');
END TRY
BEGIN CATCH
    SET @bank_denied = 1;
    PRINT 'OK: bank_account denied - ' + ERROR_MESSAGE();
END CATCH;

REVERT;

IF @update_denied = 0 THROW 52000, N'Expected UPDATE to be denied for analytics_view.', 1;
IF @bank_denied   = 0 THROW 52001, N'Expected SELECT on instructor.bank_account to be denied for analytics_view.', 1;
GO

-- 5. Inspect SQL logins
SELECT name, type_desc, is_disabled
FROM sys.server_principals
WHERE type = 'S' AND name NOT LIKE '##%';
GO

-- 6. Backup and verify integrity
BACKUP DATABASE elearning_db
TO DISK = N'$(backup_file)'
WITH INIT, CHECKSUM, STATS = 10;

RESTORE VERIFYONLY FROM DISK = N'$(backup_file)' WITH CHECKSUM;
GO
