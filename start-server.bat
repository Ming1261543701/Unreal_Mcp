@echo off
title Unreal Engine MCP Server

echo ============================================
echo    Unreal Engine MCP Server Launcher
echo ============================================
echo.

cd /d "%~dp0"

if not exist "dist\cli.js" (
    echo [ERROR] Compiled file not found: dist\cli.js
    echo [INFO] Please run: npm run build
    pause
    exit /b 1
)

if not exist ".env" (
    echo [WARNING] .env config file not found
    echo [INFO] Please create .env file and set UE_PROJECT_PATH
    echo.
)

echo [INFO] Starting MCP server...
echo [INFO] Press Ctrl+C to stop the server
echo.

node dist\cli.js

if errorlevel 1 (
    echo.
    echo [ERROR] Server failed to start
    pause
)
