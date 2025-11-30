@echo off
REM Script to start backend server only (Windows)

echo 🔧 Starting Flask Backend Server...
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python is not installed. Please install Python first.
    exit /b 1
)

REM Create virtual environment if it doesn't exist
if not exist "venv" (
    echo 📦 Creating Python virtual environment...
    python -m venv venv
)

REM Activate virtual environment
echo 📦 Activating virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies
echo 📦 Installing dependencies...
pip install -q -r requirements.txt

REM Check if port 5000 is in use and stop it
echo Checking if port 5000 is in use...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5000" ^| findstr "LISTENING"') do (
    echo ⚠️  Port 5000 is already in use (PID: %%a)
    echo 🛑 Stopping process on port 5000...
    taskkill /F /PID %%a >nul 2>&1
    timeout /t 1 /nobreak >nul
    echo ✅ Port 5000 is now available
    goto :port_cleared
)
:port_cleared

REM Check if .env exists
if not exist ".env" (
    echo 📝 Creating .env file...
    if exist ".env.example" (
        copy .env.example .env
    ) else (
        echo SECRET_KEY=dev-secret-key > .env
        echo FLASK_DEBUG=True >> .env
        echo FLASK_HOST=0.0.0.0 >> .env
        echo FLASK_PORT=5000 >> .env
        echo DATABASE_URL=sqlite:///bank_app.db >> .env
    )
)

REM Start backend
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ✅ Backend server starting...
echo 📍 API: http://localhost:5000
echo 📍 API Docs: http://localhost:5000/api/v1/products
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo Press Ctrl+C to stop the server
echo.

REM Run the server
python run.py

pause

