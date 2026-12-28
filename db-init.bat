@echo off
rem ============================================================
rem  ClubSign - initialize MySQL database clubsign from db\clubsign.sql
rem  WARNING: the sql script drops and recreates the clubsign database
rem ============================================================
call "%~dp0env.bat"

echo === initialize MySQL database clubsign (127.0.0.1:3306) ===
echo.

set "DBUSER="
set /p DBUSER=MySQL user [root]:
if "%DBUSER%"=="" set "DBUSER=root"

"%MYSQL_HOME%\bin\mysql.exe" -h 127.0.0.1 -P 3306 -u %DBUSER% -p --default-character-set=utf8mb4 < "%~dp0db\clubsign.sql"
if errorlevel 1 (
    echo.
    echo [FAILED] check MySQL service, account and privileges
    pause
    exit /b 1
)

echo.
echo [OK] database initialized, now run build.bat and deploy.bat
pause
