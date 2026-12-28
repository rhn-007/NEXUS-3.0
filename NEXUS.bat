@echo off
setlocal EnableExtensions
title NEXUS 3.0 Launcher

rem Resolve this launcher's directory; never depend on Explorer's working directory.
for %%I in ("%~dp0.") do set "NEXUS_ROOT=%%~fI"
if not exist "%NEXUS_ROOT%\pyproject.toml" (
    echo [ERROR] NEXUS repository root was not found beside NEXUS.bat.
    goto :fail
)
if not exist "%NEXUS_ROOT%\frontend\src-tauri\tauri.conf.json" (
    echo [ERROR] Tauri desktop project is missing from this checkout.
    goto :fail
)

rem Keep Python, caches, and application data isolated to this NEXUS 3.0 checkout.
set "OPENJARVIS_ROOT=%NEXUS_ROOT%"
set "UV_PROJECT_ENVIRONMENT=%NEXUS_ROOT%\.venv"
if not defined LOCALAPPDATA set "LOCALAPPDATA=%USERPROFILE%\AppData\Local"
set "NEXUS_HOME=%LOCALAPPDATA%\NEXUS"
set "UV_CACHE_DIR=%NEXUS_HOME%\uv-cache"
if not exist "%NEXUS_HOME%" mkdir "%NEXUS_HOME%"
if errorlevel 1 (
    echo [ERROR] Could not create the NEXUS data directory: "%NEXUS_HOME%"
    goto :fail
)

echo.
echo  ============================================
echo              N E X U S   3.0
echo        Personal AI - Desktop Launcher
echo  ============================================
echo.
echo [INFO] Project: "%NEXUS_ROOT%"
echo [INFO] Python environment: "%UV_PROJECT_ENVIRONMENT%"
echo [INFO] App data: "%NEXUS_HOME%"
echo.

rem Locate uv, including its standard per-user Windows install location.
where uv >nul 2>&1
if errorlevel 1 (
    if exist "%USERPROFILE%\.local\bin\uv.exe" (
        set "PATH=%USERPROFILE%\.local\bin;%PATH%"
    ) else (
        echo [ERROR] uv is required but was not found.
        echo Install it with:
        echo   powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 ^| iex"
        goto :fail
    )
)
uv --version
if errorlevel 1 (
    echo [ERROR] uv was found but could not be started.
    goto :fail
)

rem Node 20+, npm, and Rust are required by the Tauri frontend build.
where node >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js 20 or newer is required. Install it from https://nodejs.org/
    goto :fail
)
node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 20 ? 0 : 1)" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js 20 or newer is required.
    node --version
    goto :fail
)
where npm >nul 2>&1
if errorlevel 1 (
    echo [ERROR] npm was not found. Reinstall Node.js with npm included.
    goto :fail
)
where cargo >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Rust/Cargo is required to build and launch the Tauri desktop app.
    echo Install the stable toolchain from https://www.rust-lang.org/tools/install
    goto :fail
)
where ollama >nul 2>&1
if errorlevel 1 if not exist "%LOCALAPPDATA%\\Programs\\Ollama\\ollama.exe" (
    echo [ERROR] Ollama is required by the desktop backend but was not found.
    echo Install it from https://ollama.com/download and relaunch NEXUS.
    goto :fail
)

rem Refuse to take over the Vite port; never kill an unrelated listener.
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue) { exit 1 } else { exit 0 }" >nul 2>&1
if not errorlevel 1 goto :ports_ok
echo [ERROR] Port 5173 is already in use. NEXUS will not terminate that process.
echo Close the application or development server that owns port 5173, then retry.
goto :fail
:ports_ok

pushd "%NEXUS_ROOT%"
if errorlevel 1 (
    echo [ERROR] Could not enter the NEXUS repository directory.
    goto :fail
)

echo [INFO] Syncing the dedicated Python environment from uv.lock...
uv sync --locked --extra server --extra inference-cloud --extra inference-google
if errorlevel 1 (
    echo.
    echo [ERROR] Python dependency setup failed. The terminal will remain open.
    popd
    goto :fail
)
if not exist "%UV_PROJECT_ENVIRONMENT%\Scripts\python.exe" (
    echo [ERROR] The NEXUS Python environment was not created correctly.
    popd
    goto :fail
)

echo.
echo [INFO] Checking frontend dependencies...
if not exist "%NEXUS_ROOT%\frontend\node_modules\.package-lock.json" (
    echo [INFO] Installing frontend dependencies with npm ci...
    pushd "%NEXUS_ROOT%\frontend"
    call npm ci
    if errorlevel 1 (
        popd
        echo [ERROR] Frontend dependency installation failed.
        popd
        goto :fail
    )
    popd
    if not exist "%NEXUS_ROOT%\frontend\node_modules\.package-lock.json" (
        echo [ERROR] Frontend dependency installation failed.
        popd
        goto :fail
    )
)

echo.
echo [INFO] Starting the NEXUS Tauri desktop application...
echo [INFO] Tauri owns backend startup and shuts down only its child services.
echo [INFO] Keep this window open while NEXUS is running.
echo.
pushd "%NEXUS_ROOT%\frontend"
call npm run tauri -- dev
set "NEXUS_APP_EXIT=%ERRORLEVEL%"
popd
popd

if not "%NEXUS_APP_EXIT%"=="0" (
    echo.
    echo [ERROR] NEXUS exited with code %NEXUS_APP_EXIT%.
    goto :fail
)

echo.
echo [OK] NEXUS has closed.
exit /b 0

:fail
echo.
echo [NEXUS] Startup could not continue. Review the message above.
echo No unrelated processes were stopped.
echo.
pause
exit /b 1
