#!/bin/bash

# Script to stop AirPlay Receiver on macOS

echo "🛑 Stopping AirPlay Receiver on port 5000..."

# Find and kill processes on port 5000
PIDS=$(lsof -ti:5000 2>/dev/null)

if [ -z "$PIDS" ]; then
    echo "✅ Port 5000 is already free"
    exit 0
fi

for PID in $PIDS; do
    echo "   Found process: $PID"
    kill -9 $PID 2>/dev/null
done

sleep 1

# Verify
REMAINING=$(lsof -ti:5000 2>/dev/null)
if [ -z "$REMAINING" ]; then
    echo "✅ Port 5000 is now free"
else
    echo "⚠️  Warning: Could not free port 5000 completely"
    echo "   Remaining processes: $REMAINING"
    echo ""
    echo "   To permanently disable AirPlay Receiver:"
    echo "   System Settings > General > AirDrop & Handoff > AirPlay Receiver (Off)"
fi

