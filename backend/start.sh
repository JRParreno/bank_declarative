#!/bin/bash

# Script to start backend server only

echo "🔧 Starting Flask Backend Server..."
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Python is installed
if ! command -v python3 >/dev/null 2>&1; then
    echo "❌ Python 3 is not installed. Please install Python 3 first."
    exit 1
fi

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "${YELLOW}📦 Creating Python virtual environment...${NC}"
    python3 -m venv venv
fi

# Activate virtual environment
echo "${BLUE}📦 Activating virtual environment...${NC}"
source venv/bin/activate

# Install dependencies
echo "${BLUE}📦 Installing dependencies...${NC}"
pip install -q -r requirements.txt

# Check if port 5000 is in use and stop it
check_and_stop_port() {
    local port=5000
    
    # Check if port is in use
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
        else
            echo "${YELLOW}   PID: $pid${NC}"
        fi
        
        # Check if it's AirPlay Receiver on macOS (common indicators)
        local is_airplay=0
        if [[ "$OSTYPE" == "darwin"* ]]; then
            # Check server header or process name
            if [[ "$process_name" == *"AirPlay"* ]] || \
               [[ "$process_name" == *"ControlCenter"* ]] || \
               [[ "$pid" == "0" ]] || \
               [[ -z "$process_name" ]]; then
                is_airplay=1
            fi
            
            # Try to check what's responding on the port
            local server_response=$(curl -s -I http://localhost:$port 2>&1 | grep -i "Server:" || echo "")
            if [[ "$server_response" == *"AirTunes"* ]] || [[ "$server_response" == *"AirPlay"* ]]; then
                is_airplay=1
            fi
            
            # Try to kill it first
            if [[ "$pid" != "0" ]] && [[ ! -z "$pid" ]]; then
                kill -9 $pid 2>/dev/null
                sleep 2
                # Check if it's still running
                local still_running=$(lsof -ti:$port 2>/dev/null)
                if [[ ! -z "$still_running" ]]; then
                    # Couldn't kill it, likely AirPlay
                    is_airplay=1
                fi
            fi
        fi
        
        if [ "$is_airplay" == "1" ]; then
            echo "${YELLOW}   ⚠️  Detected macOS AirPlay Receiver on port 5000${NC}"
            echo "${YELLOW}   Switching to static port 5001...${NC}"
            
            # Switch to static port 5001
            return 2  # Signal to use port 5001
        fi
        
        # Try to kill the process (might fail for system processes)
        echo "${YELLOW}🛑 Attempting to stop process on port $port...${NC}"
        kill -9 $pid 2>/dev/null
        sleep 2
        
        # Verify port is free
        local still_in_use=""
        if command -v lsof >/dev/null 2>&1; then
            still_in_use=$(lsof -ti:$port 2>/dev/null)
        fi
        
        if [ -z "$still_in_use" ]; then
            echo "${GREEN}✅ Port $port is now available${NC}"
        else
            echo "${YELLOW}⚠️  Could not free port $port (may be a system service)${NC}"
            echo "${BLUE}   Please manually stop the service or use a different port${NC}"
            return 1
        fi
    else
        echo "${GREEN}✅ Port $port is available${NC}"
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
    echo "${GREEN}✅ Will use static port 5001 (AirPlay is using port 5000)${NC}"
fi

# Ensure correct port is set in .env
if [ ! -f ".env" ]; then
    echo "${YELLOW}📝 Creating .env file...${NC}"
    if [ -f ".env.example" ]; then
        cp .env.example .env
    else
        cat > .env << EOF
SECRET_KEY=dev-secret-key
FLASK_DEBUG=True
FLASK_HOST=0.0.0.0
FLASK_PORT=$USE_PORT
DATABASE_URL=sqlite:///bank_app.db
EOF
    fi
else
    # Set the determined port in .env (keep it static)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s/FLASK_PORT=[0-9]*/FLASK_PORT=$USE_PORT/g" .env 2>/dev/null
    else
        sed -i "s/FLASK_PORT=[0-9]*/FLASK_PORT=$USE_PORT/g" .env 2>/dev/null
    fi
    # Add FLASK_PORT if it doesn't exist
    if ! grep -q "^FLASK_PORT=" .env; then
        echo "FLASK_PORT=$USE_PORT" >> .env
    fi
fi

FLASK_PORT=$USE_PORT  # Use the determined port

# Update frontend to use the same port as backend (if switching to 5001)
if [ "$USE_PORT" == "5001" ]; then
    echo "${BLUE}📝 Updating frontend to use port 5001...${NC}"
    FRONTEND_CONSTANTS="../frontend/lib/core/constants/api_constants.dart"
    if [ -f "$FRONTEND_CONSTANTS" ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|http://localhost:5000/api/v1|http://localhost:5001/api/v1|g" "$FRONTEND_CONSTANTS" 2>/dev/null
            sed -i '' "s|static const String baseUrl = 'http://localhost:[0-9]*/api/v1';|static const String baseUrl = 'http://localhost:5001/api/v1';|g" "$FRONTEND_CONSTANTS" 2>/dev/null
        else
            sed -i "s|http://localhost:5000/api/v1|http://localhost:5001/api/v1|g" "$FRONTEND_CONSTANTS" 2>/dev/null
            sed -i "s|static const String baseUrl = 'http://localhost:[0-9]*/api/v1';|static const String baseUrl = 'http://localhost:5001/api/v1';|g" "$FRONTEND_CONSTANTS" 2>/dev/null
        fi
        echo "${GREEN}✅ Frontend configured to use port 5001${NC}"
    fi
fi

# Start backend
echo ""
echo "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "${GREEN}✅ Backend server starting on port $FLASK_PORT (static)...${NC}"
if [ "$USE_PORT" == "5001" ]; then
    echo "${YELLOW}   Note: Using port 5001 because AirPlay is using port 5000${NC}"
    echo "${YELLOW}   Frontend has been updated to use port 5001${NC}"
fi
echo "${BLUE}📍 API: http://localhost:$FLASK_PORT${NC}"
echo "${BLUE}📍 Swagger UI: http://localhost:$FLASK_PORT/api/docs/${NC}"
echo "${BLUE}📍 OpenAPI JSON: http://localhost:$FLASK_PORT/api/docs/swagger.json${NC}"
echo "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "${YELLOW}Press Ctrl+C to stop the server${NC}"
echo ""

# Run the server
python run.py

