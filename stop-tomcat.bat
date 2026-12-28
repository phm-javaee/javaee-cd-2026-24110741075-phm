@echo off
title ClubSign - Stop Tomcat

if not defined CATALINA_HOME (
    echo [错误] 未设置 CATALINA_HOME，请先配置为 Tomcat 9.0 的安装路径
    pause
    exit /b 1
)

call "%CATALINA_HOME%\bin\shutdown.bat" 2>nul

echo Tomcat 已停止
timeout /t 3 /nobreak >nul
