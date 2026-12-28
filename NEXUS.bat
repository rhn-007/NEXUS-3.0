@echo off
setlocal EnableExtensions
title NEXUS 3.0 Launcher

rem Resolve this launcher's directory; never depend on Explorer's working directory.
for %%I in ("%~dp0.") do set "NEXUS_ROOT=%%~fI"
if not exist "%NEXUS_ROOT%\pyproject.toml" (
    echo [ERROR] NEXUS 3.0 repository root was not found beside NEXUS.bat.
    goto :fail
)

rem Keep the imported NEXUS desktop runtime and its data outside both Git checkouts.
if not defined LOCALAPPDATA set "LOCALAPPDATA=%USERPROFILE%\AppData\Local"
set "NEXUS_HOME=%LOCALAPPDATA%\NEXUS-3.0"
set "NEXUS_SOURCE=%NEXUS_HOME%\desktop-source"
set "NEXUS_VENV=%NEXUS_HOME%\desktop-venv"
set "NEXUS_PYTHON=%NEXUS_VENV%\Scripts\python.exe"
set "MEMORY_DB=%NEXUS_HOME%\nexus_memory.db"
if not defined OLLAMA_URL set "OLLAMA_URL=http://localhost:11434"
if not defined OLLAMA_MODEL set "OLLAMA_MODEL=qwen2.5:3b"
if not defined HF_HOME set "HF_HOME=%NEXUS_HOME%\huggingface"
if not exist "%NEXUS_HOME%" mkdir "%NEXUS_HOME%"
if errorlevel 1 (
    echo [ERROR] Could not create the NEXUS data directory: "%NEXUS_HOME%"
    goto :fail
)

echo.
echo  ============================================
echo              N E X U S   3.0
echo       Native NEXUS Desktop Interface
echo  ============================================
echo.
echo [INFO] Project: "%NEXUS_ROOT%"
echo [INFO] UI source: NEXUS-2.0 / feature/nexus-desktop-ui-ultron
echo [INFO] Runtime data: "%NEXUS_HOME%"
echo [INFO] Model: %OLLAMA_MODEL%
echo.

rem The native PySide6 desktop does not need the Tauri, Node, or Rust toolchain.
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git is required to retrieve the NEXUS desktop source.
    goto :fail
)
where uv >nul 2>&1
if errorlevel 1 (
    if exist "%USERPROFILE%\.local\bin\uv.exe" (
        set "PATH=%USERPROFILE%\.local\bin;%PATH%"
    ) else (
        echo [ERROR] uv is required to create the isolated desktop environment.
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

rem Fetch the exact NEXUS 2.0 desktop branch once. The clone is kept in AppData,
rem not inside either Git repository, and NEXUS 2.0 itself is never modified.
if exist "%NEXUS_SOURCE%\desktop\main.py" goto :source_ready
if exist "%NEXUS_SOURCE%" (
    echo [ERROR] The managed desktop source folder exists but is incomplete:
    echo         "%NEXUS_SOURCE%"
    echo Remove only that incomplete folder and relaunch NEXUS.
    goto :fail
)
echo [INFO] Downloading the NEXUS 2.0 desktop implementation...
git clone --depth 1 --single-branch --branch feature/nexus-desktop-ui-ultron https://github.com/rhn-007/NEXUS-2.0.git "%NEXUS_SOURCE%"
if errorlevel 1 (
    echo [ERROR] Could not download the NEXUS 2.0 desktop source.
    goto :fail
)
:source_ready

rem Create a separate Python environment so NEXUS 3.0's framework dependencies
rem and the NEXUS 2.0 desktop dependencies cannot conflict.
if exist "%NEXUS_PYTHON%" goto :venv_ready
echo [INFO] Creating the isolated desktop Python environment...
uv venv "%NEXUS_VENV%" --python 3.13
if errorlevel 1 (
    echo [ERROR] Could not create the Python 3.13 desktop environment.
    goto :fail
)
:venv_ready
if not exist "%NEXUS_PYTHON%" (
    echo [ERROR] The desktop Python environment is incomplete.
    goto :fail
)

echo.
echo [INFO] Installing or checking NEXUS desktop dependencies...
uv pip install --python "%NEXUS_PYTHON%" -r "%NEXUS_SOURCE%\requirements.txt"
if errorlevel 1 (
    echo [ERROR] NEXUS desktop dependency installation failed.
    goto :fail
)

echo.
echo [INFO] Starting the native NEXUS desktop interface...
echo [INFO] Keep this window open while NEXUS is running.
echo.
pushd "%NEXUS_SOURCE%"
if errorlevel 1 (
    echo [ERROR] Could not enter the NEXUS desktop source directory.
    goto :fail
)
"%NEXUS_PYTHON%" -m desktop.main
set "NEXUS_APP_EXIT=%ERRORLEVEL%"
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
echo NEXUS 2.0 and unrelated processes were not modified or stopped.
echo.
pause
exit /b 1
