#!/bin/bash

echo "🛑 Stopping Offline STT System..."

# Stop monitor process
if [ -f .monitor.pid ]; then
    kill $(cat .monitor.pid) 2>/dev/null
    rm .monitor.pid
fi

# Check and kill processes
pkill -f "react-scripts start" && echo "✅ Frontend stopped" || echo "⚠️  Frontend not running"
pkill -f "node.*server.js" && echo "✅ Backend stopped" || echo "⚠️  Backend not running"
pkill -f "python.*app.py" && echo "✅ Python STT Service stopped" || echo "⚠️  Python STT Service not running"

# Clean up any remaining processes
sleep 2
lsof -ti:3000,5050,8000 2>/dev/null | xargs kill -9 2>/dev/null

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ All services stopped successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
