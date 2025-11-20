#!/bin/bash

echo "🚀 Starting Offline STT System..."

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

# Start PostgreSQL
echo -e "${BLUE}Starting PostgreSQL...${NC}"
brew services start postgresql@15

# Wait for PostgreSQL
sleep 2

# Start Python STT Service
echo -e "${BLUE}Starting Python STT Service...${NC}"
cd stt-service
source venv/bin/activate
python app.py &
STT_PID=$!
cd ..

# Wait for STT service
sleep 3

# Start Node.js Backend
echo -e "${BLUE}Starting Node.js Backend...${NC}"
cd backend
npm run dev &
BACKEND_PID=$!
cd ..

# Wait for backend
sleep 3

# Start React Frontend
echo -e "${BLUE}Starting React Frontend...${NC}"
cd stt-service/frontend
npm start &
FRONTEND_PID=$!
cd ../..

echo -e "${GREEN}✅ All services started!${NC}"
echo ""
echo "Frontend: http://localhost:3000"
echo "Backend:  http://localhost:5050"
echo "STT:      http://localhost:8000"
echo ""
echo "Press Ctrl+C to stop all services"

# Cleanup on exit
trap "kill $STT_PID $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit" INT TERM

wait
