@echo off
REM ==============================================================
REM Scene 42 - one-click build + automatic logging (Member 6)
REM Double-click this file. Nothing to type.
REM If your server name is different, change SERVER below
REM (it is the "Server name" shown when you open SSMS).
REM If you get an error about "-C", delete -C from the CONN line.
REM ==============================================================
setlocal EnableExtensions
cd /d "%~dp0"
set "SERVER=.\SQLEXPRESS"
set "DB=Scene42"
set "CONN=-S %SERVER% -E -C -b"
set "LOG=logs\run_log.txt"
if not exist logs mkdir logs
if not exist outputs mkdir outputs

echo ============================================ >> "%LOG%"
echo Run started: %date% %time% >> "%LOG%"
echo Server: %SERVER%   Database: %DB% >> "%LOG%"
echo Building Scene 42 ... please wait.

sqlcmd %CONN% -Q "IF DB_ID('%DB%') IS NULL CREATE DATABASE [%DB%]" >> "%LOG%" 2>&1
call :check "Create database %DB% (if missing)"
if defined FAILED goto :done

sqlcmd %CONN% -d %DB% -i sql\run_all.sql -o logs\build_output.txt
call :check "Full build: skeleton, tables, data, queries (see logs\build_output.txt)"
if defined FAILED goto :done

sqlcmd %CONN% -d %DB% -i sql\script_cast_queries.sql -o outputs\actual_Q1_Q8_cast.txt
call :check "Q1, Q8a, Q8b  -> outputs\actual_Q1_Q8_cast.txt"
sqlcmd %CONN% -d %DB% -i sql\locations_schedule_queries.sql -o outputs\actual_Q2_Q5_Q7_locations.txt
call :check "Q2, Q5, Q7    -> outputs\actual_Q2_Q5_Q7_locations.txt"
sqlcmd %CONN% -d %DB% -i sql\continuity_queries.sql -o outputs\actual_Q3_continuity.txt
call :check "Q3, Q3b       -> outputs\actual_Q3_continuity.txt"
sqlcmd %CONN% -d %DB% -i sql\crew_equipment_queries.sql -o outputs\actual_Q4_Q6_crew_equipment.txt
call :check "Q4, Q6        -> outputs\actual_Q4_Q6_crew_equipment.txt"
sqlcmd %CONN% -d %DB% -i sql\q9_call_sheet.sql -o outputs\actual_Q9_call_sheet.txt
call :check "Q9 call sheet -> outputs\actual_Q9_call_sheet.txt"
sqlcmd %CONN% -d %DB% -i sql\30_constraint_demo.sql -o outputs\actual_constraint_demo.txt
call :check "Constraint demo -> outputs\actual_constraint_demo.txt"

sqlcmd %CONN% -d %DB% -h -1 -Q "SET NOCOUNT ON; SELECT CONCAT('Summary: tables=',(SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('scene42')),' scenes=',(SELECT COUNT(*) FROM scene42.scene),' schedule_rows=',(SELECT COUNT(*) FROM scene42.scene_schedule))" >> "%LOG%" 2>&1

:done
if defined FAILED (
  echo RESULT: FAILED - open logs\build_output.txt and send me the first error. >> "%LOG%"
  echo.
  echo RESULT: FAILED. Open logs\build_output.txt and send the first error message.
) else (
  echo RESULT: ALL STEPS OK >> "%LOG%"
  echo.
  echo RESULT: ALL STEPS OK. Results are in the outputs folder, log in logs\run_log.txt
)
echo. >> "%LOG%"
pause
exit /b

:check
if errorlevel 1 (
  echo [FAILED] %~1 >> "%LOG%"
  echo [FAILED] %~1
  set "FAILED=1"
) else (
  echo [OK]     %~1 >> "%LOG%"
  echo [OK]     %~1
)
goto :eof
