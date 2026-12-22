/* ============================================================================
   E-Learning Platform - Database Installer
   Executes schema, programmability, and sample data scripts in sequence.

   Run from inside the sql/ directory (sqlcmd resolves :r relative to cwd):
     sqlcmd -S .\SQLEXPRESS -E -I -b -i install.sql

   In SSMS: enable Query > SQLCMD Mode, open from sql/, and execute.
   ============================================================================ */
:on error exit

:r schema.sql
:r programmability.sql
:r sample_data.sql
