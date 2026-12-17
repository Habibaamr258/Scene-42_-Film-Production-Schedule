@echo off
REM ==============================================================
REM Scene 42 - one-click build + automatic logging (Member 6)
REM Double-click this file from the repository root. Nothing to type.
REM If your server name is different, change SERVER below
REM (it is the Server name shown when you open SSMS).
REM ==============================================================
setlocal EnableExtensions
cd /d "%~dp0"
set "SERVER=.\SQLEXPRESS"
set "DB=Scene42"
set "LOG=logs\run_log.txt"
set "FAILED="
if not exist logs mkdir logs
if not exist outputs mkdir outputs

echo ============================================ >> "%LOG%"
echo Run started: %date% %time% >> "%LOG%"
echo Server: %SERVER%   Database: %DB% >> "%LOG%"
echo Folder: %CD% >> "%LOG%"
echo Building Scene 42 ... please wait.

REM --- 1) find out if this sqlcmd accepts -C (trust server certificate)
sqlcmd -S %SERVER% -E -C -b -Q "SELECT 1" >nul 2>&1
if errorlevel 1 goto :noC
set "CONN=-S %SERVER% -E -C -b"
goto :connected
:noC
set "CONN=-S %SERVER% -E -b"
:connected

REM --- 2) test the connection and show the real error if it fails
sqlcmd %CONN% -Q "SELECT @@SERVERNAME" >> "%LOG%" 2>&1
call :check "Connect to server %SERVER%"
if defined FAILED goto :done

sqlcmd %CONN% -Q "IF DB_ID('%DB%') IS NULL CREATE DATABASE [%DB%]" >> "%LOG%" 2>&1
call :check "Create database %DB% if missing"
if defined FAILED goto :done

REM --- 3) full build: skeleton, tables, data, queries
sqlcmd %CONN% -d %DB% -i sql\run_all.sql -o logs\build_output.txt
call :check "Full build - see logs\build_output.txt"
if defined FAILED goto :done

REM --- 4) save every query result in its own file
sqlcmd %CONN% -d %DB% -i sql\script_cast_queries.sql -o outputs\actual_Q1_Q8_cast.txt
call :check "Q1 and Q8 saved to outputs\actual_Q1_Q8_cast.txt"
sqlcmd %CONN% -d %DB% -i sql\locations_schedule_queries.sql -o outputs\actual_Q2_Q5_Q7_locations.txt
call :check "Q2 Q5 Q7 saved to outputs\actual_Q2_Q5_Q7_locations.txt"
sqlcmd %CONN% -d %DB% -i sql\continuity_queries.sql -o outputs\actual_Q3_continuity.txt
call :check "Q3 saved to outputs\actual_Q3_continuity.txt"
sqlcmd %CONN% -d %DB% -i sql\crew_equipment_queries.sql -o outputs\actual_Q4_Q6_crew_equipment.txt
call :check "Q4 and Q6 saved to outputs\actual_Q4_Q6_crew_equipment.txt"
sqlcmd %CONN% -d %DB% -i sql\q9_call_sheet.sql -o outputs\actual_Q9_call_sheet.txt
call :check "Q9 saved to outputs\actual_Q9_call_sheet.txt"

REM --- 5) constraint demo: every statement in it SHOULD be rejected, so no -b here
sqlcmd -S %SERVER% -E -C -d %DB% -i sql\30_constraint_demo.sql -o outputs\actual_constraint_demo.txt
if errorlevel 1 sqlcmd -S %SERVER% -E -d %DB% -i sql\30_constraint_demo.sql -o outputs\actual_constraint_demo.txt
call :check "Constraint demo saved to outputs\actual_constraint_demo.txt"

sqlcmd %CONN% -d %DB% -h -1 -Q "SET NOCOUNT ON; SELECT CONCAT('Summary: tables=',(SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('scene42')),' scenes=',(SELECT COUNT(*) FROM scene42.scene),' schedule_rows=',(SELECT COUNT(*) FROM scene42.scene_schedule))" >> "%LOG%" 2>&1

:done
if defined FAILED goto :failed
echo RESULT: ALL STEPS OK >> "%LOG%"
echo.
echo RESULT: ALL STEPS OK. Results are in the outputs folder, log in logs\run_log.txt
goto :end

:failed
echo RESULT: FAILED >> "%LOG%"
echo.
echo RESULT: FAILED. Last lines of the log:
echo --------------------------------------------
powershell -NoProfile -Command "Get-Content 'logs\run_log.txt' -Tail 12"
echo --------------------------------------------
if exist logs\build_output.txt (
  echo First errors in logs\build_output.txt:
  findstr /n /i /c:"Msg " /c:"Sqlcmd:" logs\build_output.txt
)

:end
echo. >> "%LOG%"
pause
exit /b

:check
if errorlevel 1 goto :check_fail
echo [OK]     %~1
echo [OK]     %~1 >> "%LOG%"
goto :eof
:check_fail
echo [FAILED] %~1
echo [FAILED] %~1 >> "%LOG%"
set "FAILED=1"
goto :eof
