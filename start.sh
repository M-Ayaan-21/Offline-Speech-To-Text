#!/bin/bash

echo "🚀 Starting Offline STT System..."

# Kill any existing processes
pkill -f "python.*app.py" 2>/dev/null
pkill -f "node.*server.js" 2>/dev/null
pkill -f "react-scripts start" 2>/dev/null

mkdir -p logs uploads

echo "Starting Python STT Service on port 8000..."
cd stt-service
source venv/bin/activate
nohup python app.py > ../logs/stt-service.log 2>&1 &
STT_PID=$!
echo "✅ Python STT Service started (PID: $STT_PID)"
cd ..

sleep 5

echo "Starting Node.js Backend on port 5050..."
cd backend
nohup npm run dev > ../logs/backend.log 2>&1 &
BACKEND_PID=$!
echo "✅ Backend started (PID: $BACKEND_PID)"
cd ..

sleep 3

echo "Starting React Frontend on port 3000..."
cd frontend
nohup npm start > ../logs/frontend.log 2>&1 &
FRONTEND_PID=$!
echo "✅ Frontend started (PID: $FRONTEND_PID)"
cd ..

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ All services started successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📱 Frontend:    http://localhost:3000"
echo "🔧 Backend:     http://localhost:5050"
echo "🎙️  STT Service: http://localhost:8000"
echo ""
echo "📋 To view logs:"
echo "   Frontend:    tail -f logs/frontend.log"
echo "   Backend:     tail -f logs/backend.log"
echo "   STT Service: tail -f logs/stt-service.log"
echo ""
echo "🛑 To stop all services, run: ./stop.sh"
echo ""
echo "⚠️  Wait 30 seconds before using the app"

# Monitor and auto-restart if services die
while true; do
    sleep 30
    
    if ! pgrep -f "python.*app.py" > /dev/null; then
        echo "⚠️  STT Service died, restarting..."
        cd stt-service
        source venv/bin/activate
        nohup python app.py >> ../logs/stt-service.log 2>&1 &
        cd ..
    fi
    
    if ! pgrep -f "node.*server.js" > /dev/null; then
        echo "⚠️  Backend died, restarting..."
        cd backend
        nohup npm run dev >> ../logs/backend.log 2>&1 &
        cd ..
    fi
done &

echo $! > .monitor.pid

sleep 5
open http://localhost:3000 2>/dev/null || echo "🌐 Open http://localhost:3000 in your browser"
