@echo off
setlocal enabledelayedexpansion

REM Jaguar Metrics - Build and Run Script for Windows
REM This script compiles the Java application and provides options to run different components

echo 🔧 Jaguar Metrics - Build and Run System
echo ========================================

REM Set environment variables if not set
if "%BROKER_HOST%"=="" set BROKER_HOST=localhost
if "%DB_HOST%"=="" set DB_HOST=localhost
if "%DB_PORT%"=="" set DB_PORT=3306
if "%DB_NAME%"=="" set DB_NAME=jaguar_metrics
if "%DB_USER%"=="" set DB_USER=root
if "%DB_PASSWORD%"=="" set DB_PASSWORD=root

echo Environment:
echo   BROKER_HOST: %BROKER_HOST%
echo   DB_HOST: %DB_HOST%
echo.

REM Check if Maven is installed
mvn --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Maven is not installed. Please install Maven first.
    exit /b 1
)

REM Handle commands
if "%1"=="build" goto build_app
if "%1"=="spo2" goto run_spo2
if "%1"=="temp" goto run_temp
if "%1"=="vfc" goto run_vfc
if "%1"=="vitesse" goto run_vitesse
if "%1"=="consumer" goto run_consumer
if "%1"=="main" goto run_main
if "%1"=="all-producers" goto start_all_producers
if "%1"=="docker-up" goto docker_up
if "%1"=="docker-down" goto docker_down
if "%1"=="logs" goto show_logs
if "%1"=="help" goto show_usage
if "%1"=="-h" goto show_usage
if "%1"=="--help" goto show_usage
if "%1"=="" goto show_usage

echo ❌ Unknown command: %1
echo.
goto show_usage

:build_app
echo 📦 Building Java application...
mvn clean compile package
if errorlevel 1 (
    echo ❌ Build failed!
    exit /b 1
)
echo ✅ Build successful!
goto :eof

:run_spo2
call :build_app
if errorlevel 1 exit /b 1
set delay=%2
if "%delay%"=="" set delay=2
echo 🚀 Starting SPO2 Producer (sending every %delay%s)...
:loop_spo2
echo %date% %time%: Sending SPO2 message...
java -cp "target/classes;%MAVEN_CLASSPATH%" main.java.Prod_SPO2
timeout /t %delay% /nobreak >nul
goto loop_spo2

:run_temp
call :build_app
if errorlevel 1 exit /b 1
set delay=%2
if "%delay%"=="" set delay=2
echo 🚀 Starting Temperature Producer (sending every %delay%s)...
:loop_temp
echo %date% %time%: Sending Temperature message...
java -cp "target/classes;%MAVEN_CLASSPATH%" main.java.Prod_Temp
timeout /t %delay% /nobreak >nul
goto loop_temp

:run_vfc
call :build_app
if errorlevel 1 exit /b 1
set delay=%2
if "%delay%"=="" set delay=2
echo 🚀 Starting Heart Rate Producer (sending every %delay%s)...
:loop_vfc
echo %date% %time%: Sending Heart Rate message...
java -cp "target/classes;%MAVEN_CLASSPATH%" main.java.Prod_VFC
timeout /t %delay% /nobreak >nul
goto loop_vfc

:run_vitesse
call :build_app
if errorlevel 1 exit /b 1
set delay=%2
if "%delay%"=="" set delay=2
echo 🚀 Starting Speed Producer (sending every %delay%s)...
:loop_vitesse
echo %date% %time%: Sending Speed message...
java -cp "target/classes;%MAVEN_CLASSPATH%" main.java.Prod_Vitesse
timeout /t %delay% /nobreak >nul
goto loop_vitesse

:run_consumer
call :build_app
if errorlevel 1 exit /b 1
echo 🎯 Starting Emergency Consumer...
java -cp "target/classes;%MAVEN_CLASSPATH%" main.java.Cons_urgence
goto :eof

:run_main
call :build_app
if errorlevel 1 exit /b 1
echo 🎯 Starting Main Emergency Monitoring System...
java -cp "target/classes;%MAVEN_CLASSPATH%" main.java.Main_urgence
goto :eof

:start_all_producers
call :build_app
if errorlevel 1 exit /b 1
echo 🚀 Starting all producers...
echo Note: Run each producer in a separate command window for best results.
echo.
echo To start all producers, open 4 separate command windows and run:
echo   run.bat spo2 3
echo   run.bat temp 4
echo   run.bat vfc 2
echo   run.bat vitesse 5
echo.
echo Or use Docker: run.bat docker-up
goto :eof

:docker_up
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not installed. Please install Docker and Docker Compose first.
    exit /b 1
)
echo 🐳 Starting Docker services...
docker-compose up -d
echo ✅ Docker services started!
echo 🌐 Web interface: http://localhost:3000
echo 🐰 RabbitMQ Management: http://localhost:15672 (guest/guest)
goto :eof

:docker_down
echo 🐳 Stopping Docker services...
docker-compose down
echo ✅ Docker services stopped!
goto :eof

:show_logs
echo 📋 Docker logs:
docker-compose logs -f
goto :eof

:show_usage
echo Usage: %0 [command] [options]
echo.
echo Commands:
echo   build                    - Build the Java application
echo   spo2 [delay]            - Run SPO2 producer (default delay: 2s)
echo   temp [delay]            - Run Temperature producer (default delay: 2s)
echo   vfc [delay]             - Run Heart Rate producer (default delay: 2s)
echo   vitesse [delay]         - Run Speed producer (default delay: 2s)
echo   consumer                - Run emergency consumer
echo   main                    - Run main emergency monitoring system
echo   all-producers           - Instructions for starting all producers
echo   docker-up               - Start Docker services
echo   docker-down             - Stop Docker services
echo   logs                    - Show Docker logs
echo.
echo Examples:
echo   %0 build
echo   %0 spo2 3                # Send SPO2 readings every 3 seconds
echo   %0 consumer              # Start emergency consumer
echo   %0 docker-up             # Start all services with Docker
echo.
goto :eof
