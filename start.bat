@echo off
REM Script to start both backend and frontend services (Windows)

echo 🚀 Starting Declarative Bank Application...
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python is not installed. Please install Python first.
    exit /b 1
)

REM Check if Flutter is installed
flutter --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Flutter is not installed. Please install Flutter first.
    exit /b 1
)

REM Create virtual environment if it doesn't exist
if not exist "backend\venv" (
    echo 📦 Creating Python virtual environment...
    cd backend
    python -m venv venv
    cd ..
)

REM Activate virtual environment and install backend dependencies
echo 📦 Setting up backend...
cd backend
call venv\Scripts\activate.bat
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
    copy .env.example .env 2>nul || (
        echo SECRET_KEY=dev-secret-key > .env
        echo FLASK_DEBUG=True >> .env
        echo FLASK_HOST=0.0.0.0 >> .env
        echo FLASK_PORT=5000 >> .env
        echo DATABASE_URL=sqlite:///bank_app.db >> .env
    )
)

REM Start backend in new window
echo 🔧 Starting Flask backend on http://localhost:5000...
start "Backend Server" cmd /k "venv\Scripts\activate.bat && python run.py"
cd ..

REM Wait a bit for backend to start
timeout /t 3 /nobreak >nul

REM Setup frontend
echo.
echo 📱 Setting up frontend...
cd frontend

REM Install Flutter dependencies
echo 📦 Installing Flutter dependencies...
flutter pub get >nul 2>&1

REM Start frontend
echo 🚀 Starting Flutter frontend...
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo ✅ Services are starting!
echo 📍 Backend API: http://localhost:5000
echo 📍 Frontend: Will start on your default Flutter port
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo Press Ctrl+C to stop services
echo.

flutter run

pause

