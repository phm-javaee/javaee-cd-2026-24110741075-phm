@echo off
chcp 65001 >nul
title ClubSign - Tomcat 9

rem 由 env.bat 统一提供 JAVA_HOME（JDK 1.8）与 CATALINA_HOME（Tomcat 9.0）
call "%~dp0env.bat"
if not exist "%JAVA_HOME%\bin\java.exe" (
    echo [错误] 未找到 JDK，请修改 env.bat 中的 CLUBSIGN_JDK
    pause
    exit /b 1
)
if not exist "%CATALINA_HOME%\bin\startup.bat" (
    echo [错误] 未找到 Tomcat 9，请修改 env.bat 中的 CLUBSIGN_TOMCAT
    pause
    exit /b 1
)

echo ============================================
echo   ClubSign - 校园社团活动报名与签到系统
echo   启动 Tomcat 9 (JDK 8)
echo ============================================
echo.
echo 访问地址: http://localhost:8080/ClubSign/
echo 演示账号: admin/admin123 , student1~3 / 123456
echo.
echo 按 Ctrl+C 可停止服务器
echo ============================================
echo.

call "%CATALINA_HOME%\bin\startup.bat"

echo.
echo Tomcat 正在启动，请稍等约 10 秒...
echo.

:wait
timeout /t 2 /nobreak >nul
curl -s -o nul -w "HTTP %%{http_code}" http://localhost:8080/ClubSign/toLogin.action 2>nul | findstr "200" >nul
if %errorlevel%==0 (
    echo.
    echo [OK] 服务器已就绪！请打开浏览器访问: http://localhost:8080/ClubSign/
    echo.
) else (
    goto wait
)

pause
