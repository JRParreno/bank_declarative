#!/bin/bash

# Script to start both backend and frontend services

echo "🚀 Starting Declarative Bank Application..."
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if Python is installed
if ! command_exists python3; then
    echo "❌ Python 3 is not installed. Please install Python 3 first."
    exit 1
fi

# Check if Flutter is installed
if ! command_exists flutter; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Create virtual environment if it doesn't exist
if [ ! -d "backend/venv" ]; then
    echo "${YELLOW}📦 Creating Python virtual environment...${NC}"
    cd backend
    python3 -m venv venv
    cd ..
fi

# Activate virtual environment and install backend dependencies
echo "${BLUE}📦 Setting up backend...${NC}"
cd backend
source venv/bin/activate 2>/dev/null || source venv/Scripts/activate
pip install -q -r requirements.txt

# Check if .env exists, if not create from example
if [ ! -f ".env" ]; then
    echo "${YELLOW}📝 Creating .env file...${NC}"
    cp .env.example .env 2>/dev/null || echo "SECRET_KEY=dev-secret-key
FLASK_DEBUG=True
FLASK_HOST=0.0.0.0
FLASK_PORT=5000
DATABASE_URL=sqlite:///bank_app.db" > .env
fi

# Check if port 5000 is in use and stop it
check_and_stop_port() {
    local port=5000
    local pid=""
    local process_name=""
    
    if command -v lsof >/dev/null 2>&1; then
        pid=$(lsof -ti:$port 2>/dev/null | head -1)
        if [ ! -z "$pid" ]; then
            process_name=$(ps -p $pid -o comm= 2>/dev/null | head -1)
        fi
    elif command -v netstat >/dev/null 2>&1; then
        pid=$(netstat -anv 2>/dev/null | grep ":$port " | grep LISTEN | awk '{print $9}' | head -1)
    fi
    
    if [ ! -z "$pid" ]; then
        echo "${YELLOW}⚠️  Port $port is already in use${NC}"
        if [ ! -z "$process_name" ]; then
            echo "${YELLOW}   Process: $process_name (PID: $pid)${NC}"
        fi
        
        # Check if it's AirPlay Receiver on macOS
        if [[ "$OSTYPE" == "darwin"* ]] && ([[ "$process_name" == *"ControlCenter"* ]] || [[ "$pid" == "0" ]] || lsof -ti:$port | grep -q "0"); then
            echo "${YELLOW}   Detected macOS AirPlay Receiver on port 5000${NC}"
            echo "${YELLOW}   Will switch to static port 5001...${NC}"
            return 2  # Signal to use port 5001
        fi
        
        echo "${YELLOW}🛑 Stopping process on port $port...${NC}"
        kill -9 $pid 2>/dev/null
        sleep 2
        
        # Verify
        local still_in_use=""
        if command -v lsof >/dev/null 2>&1; then
            still_in_use=$(lsof -ti:$port 2>/dev/null)
        fi
        
        if [ -z "$still_in_use" ]; then
            echo "${GREEN}✅ Port $port is now available${NC}"
        else
            echo "${YELLOW}⚠️  Could not free port $port${NC}"
            echo "${YELLOW}   Please disable AirPlay Receiver and try again${NC}"
            return 1
        fi
    fi
    return 0
}

# Check and stop port if in use
PORT_RESULT=0
check_and_stop_port
PORT_RESULT=$?

# Determine which port to use (5000 by default, 5001 if AirPlay detected)
USE_PORT=5000
if [ "$PORT_RESULT" == "2" ]; then
    USE_PORT=5001
    echo "${GREEN}✅ Backend will use static port 5001 (AirPlay is using port 5000)${NC}"
    # Update backend .env to use port 5001
    if [ -f "backend/.env" ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s/FLASK_PORT=[0-9]*/FLASK_PORT=5001/g" backend/.env 2>/dev/null
        else
            sed -i "s/FLASK_PORT=[0-9]*/FLASK_PORT=5001/g" backend/.env 2>/dev/null
        fi
    fi
fi

# Read actual port from .env (if exists)
if [ -f ".env" ]; then
    ACTUAL_PORT=$(grep "^FLASK_PORT=" .env | cut -d'=' -f2 | tr -d '\r' | tr -d ' ')
    if [ ! -z "$ACTUAL_PORT" ]; then
        USE_PORT=$ACTUAL_PORT
    fi
fi

# Start backend in background
echo "${GREEN}🔧 Starting Flask backend on http://localhost:$USE_PORT...${NC}"
if [ "$USE_PORT" == "5001" ]; then
    echo "${YELLOW}   Note: Using port 5001 because AirPlay is using port 5000${NC}"
fi
python run.py > ../backend.log 2>&1 &
BACKEND_PID=$!
cd ..

# Update frontend to use the same port as backend
if [ "$USE_PORT" == "5001" ]; then
    echo "${BLUE}📝 Updating frontend to use port 5001...${NC}"
    FRONTEND_CONSTANTS="frontend/lib/core/constants/api_constants.dart"
    if [ -f "$FRONTEND_CONSTANTS" ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|static const String baseUrl = 'http://localhost:[0-9]*/api/v1';|static const String baseUrl = 'http://localhost:5001/api/v1';|g" "$FRONTEND_CONSTANTS" 2>/dev/null
        else
            sed -i "s|static const String baseUrl = 'http://localhost:[0-9]*/api/v1';|static const String baseUrl = 'http://localhost:5001/api/v1';|g" "$FRONTEND_CONSTANTS" 2>/dev/null
        fi
        echo "${GREEN}✅ Frontend configured to use port 5001${NC}"
    fi
fi

# Wait a bit for backend to start
sleep 3

# Check if backend started successfully
if ps -p $BACKEND_PID > /dev/null; then
    echo "${GREEN}✅ Backend started successfully (PID: $BACKEND_PID)${NC}"
else
    echo "${YELLOW}⚠️  Backend may have failed to start. Check backend.log${NC}"
fi

# Setup frontend
echo ""
echo "${BLUE}📱 Setting up frontend...${NC}"
cd frontend

# Install Flutter dependencies
echo "${BLUE}📦 Installing Flutter dependencies...${NC}"
flutter pub get > /dev/null 2>&1

# Start frontend
echo "${GREEN}🚀 Starting Flutter frontend...${NC}"
echo ""
# Determine backend port for display
BACKEND_DISPLAY_PORT=5000
if [ "$USE_PORT" == "5001" ]; then
    BACKEND_DISPLAY_PORT=5001
fi

echo "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "${GREEN}✅ Services are starting!${NC}"
echo "${BLUE}📍 Backend API: http://localhost:$BACKEND_DISPLAY_PORT${NC}"
echo "${BLUE}📍 Swagger UI: http://localhost:$BACKEND_DISPLAY_PORT/api/docs/${NC}"
if [ "$USE_PORT" == "5001" ]; then
    echo "${YELLOW}   Note: Using port 5001 (AirPlay is using port 5000)${NC}"
fi
echo "${BLUE}📍 Frontend: Will start on your default Flutter port${NC}"
echo "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "${YELLOW}Press Ctrl+C to stop all services${NC}"
echo ""

# Function to cleanup on exit
cleanup() {
    echo ""
    echo "${YELLOW}🛑 Stopping services...${NC}"
    kill $BACKEND_PID 2>/dev/null
    echo "${GREEN}✅ All services stopped${NC}"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Start Flutter (this will block)
flutter run

# If flutter run exits, cleanup
cleanup

