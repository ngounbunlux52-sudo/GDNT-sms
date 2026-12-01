@echo off
setlocal
cd /d "%~dp0"
where python >nul 2>nul || (echo Python 3.12 is required. & exit /b 1)
if not exist ".venv\Scripts\python.exe" python -m venv .venv
if errorlevel 1 (echo Failed to create virtual environment. & exit /b 1)
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 (echo Failed to install Python dependencies. & exit /b 1)
set "PATH=%CD%\.venv\Scripts;%PATH%"
pushd frontend
call npm ci
if errorlevel 1 (popd & echo Failed to install frontend dependencies. & exit /b 1)
popd
if not exist data mkdir data
echo Setup complete. Run start.bat to launch.
