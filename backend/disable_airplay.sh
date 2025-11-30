#!/bin/bash

# Script to disable AirPlay Receiver on macOS (requires admin password)

echo "🛑 Disabling AirPlay Receiver on macOS..."
echo ""

if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This script is for macOS only"
    exit 1
fi

echo "This will disable AirPlay Receiver to free up port 5000."
echo "You may be asked for your administrator password."
echo ""

# Disable AirPlay Receiver
echo "Disabling AirPlay Receiver..."
sudo defaults write com.apple.controlcenter.plist AirplayRecieverEnabled -bool false 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✅ AirPlay Receiver disabled"
    
    # Kill ControlCenter to apply changes
    echo "Restarting Control Center..."
    killall ControlCenter 2>/dev/null
    
    # Also try to kill any existing AirPlay processes
    echo "Stopping AirPlay processes..."
    sudo killall AirPlayXPCHelper 2>/dev/null
    
    sleep 2
    
    # Check if port 5000 is now free
    if [ -z "$(lsof -ti:5000 2>/dev/null)" ]; then
        echo "✅ Port 5000 is now free!"
    else
        echo "⚠️  Port 5000 may still be in use. Try restarting your Mac or check System Settings."
    fi
else
    echo "❌ Failed to disable AirPlay Receiver. You may need to do it manually:"
    echo "   System Settings > General > AirDrop & Handoff > AirPlay Receiver (Off)"
fi

echo ""
echo "To re-enable AirPlay Receiver later:"
echo "   sudo defaults write com.apple.controlcenter.plist AirplayRecieverEnabled -bool true"

