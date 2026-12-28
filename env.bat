@echo off
rem ============================================================
rem  ClubSign project-level environment script
rem  Usage: in a cmd window run  call env.bat
rem         then java javac mvn mysql git catalina are on PATH
rem  Affects current cmd window only; system variables untouched
rem ============================================================

if not defined CLUBSIGN_JDK    set "CLUBSIGN_JDK=D:\Java\jdk1.8.0_504"
if not defined CLUBSIGN_TOMCAT set "CLUBSIGN_TOMCAT=D:\apache-tomcat-9.0.121"
if not defined CLUBSIGN_MAVEN  set "CLUBSIGN_MAVEN=D:\apache-maven-3.9.16"
if not defined CLUBSIGN_MYSQL  set "CLUBSIGN_MYSQL=C:\Program Files\MySQL\MySQL Server 8.0"
if not defined CLUBSIGN_GIT    set "CLUBSIGN_GIT=C:\Program Files\Git"

set "JAVA_HOME=%CLUBSIGN_JDK%"
set "CATALINA_HOME=%CLUBSIGN_TOMCAT%"
set "M2_HOME=%CLUBSIGN_MAVEN%"
set "MAVEN_HOME=%CLUBSIGN_MAVEN%"
set "MYSQL_HOME=%CLUBSIGN_MYSQL%"
set "PATH=%CLUBSIGN_JDK%\bin;%CLUBSIGN_MAVEN%\bin;%CLUBSIGN_TOMCAT%\bin;%CLUBSIGN_MYSQL%\bin;%CLUBSIGN_GIT%\cmd;%PATH%"

if not exist "%JAVA_HOME%\bin\javac.exe" echo [WARN] JDK not found: %JAVA_HOME%
if not exist "%CATALINA_HOME%\bin\startup.bat" echo [WARN] Tomcat not found: %CATALINA_HOME%
if not exist "%M2_HOME%\bin\mvn.cmd" echo [WARN] Maven not found: %M2_HOME%
if not exist "%MYSQL_HOME%\bin\mysql.exe" echo [WARN] MySQL client not found: %MYSQL_HOME%
if not exist "%CLUBSIGN_GIT%\cmd\git.exe" echo [WARN] Git not found: %CLUBSIGN_GIT%

for /f "tokens=2" %%v in ('javac -version 2^>^&1') do set "JAVA_VER=%%v"

echo [env] JAVA_HOME     = %JAVA_HOME%  ^(javac %JAVA_VER%^)
echo [env] CATALINA_HOME = %CATALINA_HOME%
echo [env] M2_HOME       = %M2_HOME%
echo [env] MYSQL_HOME    = %MYSQL_HOME%
echo [env] GIT           = %CLUBSIGN_GIT%

set "JAVA_VER="
