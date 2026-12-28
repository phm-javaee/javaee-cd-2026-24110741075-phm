@echo off
rem ============================================================
rem  ClubSign - Maven build (JDK 8)  ->  target\ClubSign.war
rem ============================================================
call "%~dp0env.bat"
echo.
echo === Maven build: ClubSign (JDK 8, UTF-8) ===
echo.

pushd "%~dp0"
call mvn -B clean package
set "RC=%ERRORLEVEL%"
popd

if not "%RC%"=="0" (
    echo.
    echo [FAILED] mvn build failed, see log above
    pause
    exit /b %RC%
)

if exist "%~dp0target\ClubSign.war" (
    for %%f in ("%~dp0target\ClubSign.war") do echo [OK] target\ClubSign.war ^(%%~zf bytes^)
    echo Next step: run deploy.bat to deploy on Tomcat 9
) else (
    echo [FAILED] target\ClubSign.war not found
    exit /b 1
)
pause
