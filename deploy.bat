@echo off
rem ============================================================
rem  ClubSign - deploy target\ClubSign.war to Tomcat 9 and restart
rem  Usage: build.bat first, then double-click this file
rem ============================================================
call "%~dp0env.bat"

set "WAR=%~dp0target\ClubSign.war"
set "APPURL=http://localhost:8080/ClubSign/toLogin.action"

if not exist "%WAR%" (
    echo [ERROR] %WAR% not found, run build.bat first
    pause
    exit /b 1
)
if not exist "%CATALINA_HOME%\bin\startup.bat" (
    echo [ERROR] invalid CATALINA_HOME: %CATALINA_HOME%
    pause
    exit /b 1
)

echo.
echo [1/4] shutting down Tomcat ...
call "%CATALINA_HOME%\bin\shutdown.bat" >nul 2>&1
set "DTRY=0"
:waitdown
curl -s -o nul --max-time 2 "%APPURL%" >nul 2>&1
if errorlevel 1 goto down_ok
set /a DTRY+=1
if %DTRY% GEQ 15 goto down_ok
ping -n 3 127.0.0.1 >nul
goto waitdown
:down_ok

echo [2/4] cleaning previous deployment ...
if exist "%CATALINA_HOME%\webapps\ClubSign" rmdir /s /q "%CATALINA_HOME%\webapps\ClubSign"
if exist "%CATALINA_HOME%\webapps\ClubSign.war" del /q "%CATALINA_HOME%\webapps\ClubSign.war"

echo [3/4] copying new war ...
copy /y "%WAR%" "%CATALINA_HOME%\webapps\ClubSign.war" >nul

echo [4/4] starting Tomcat ...
call "%CATALINA_HOME%\bin\startup.bat" >nul

echo.
echo waiting for application (max 120s) ...
set "TRY=0"
:waitup
curl -s -o nul -w "%%{http_code}" --max-time 5 "%APPURL%" > "%TEMP%\clubsign_probe.txt" 2>nul
set "PROBE="
set /p PROBE=<"%TEMP%\clubsign_probe.txt"
if "%PROBE%"=="200" goto ready
set /a TRY+=1
if %TRY% GEQ 60 goto notready
ping -n 3 127.0.0.1 >nul
goto waitup

:ready
echo.
echo [OK] deployed: http://localhost:8080/ClubSign/
pause
exit /b 0

:notready
echo.
echo [WARN] not ready in 120s, check %CATALINA_HOME%\logs
pause
exit /b 1
