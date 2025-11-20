#!/bin/bash

echo "📊 Offline STT System Status"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

check_service() {
    local service_name=$1
    local port=$2
    local url=$3
    
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null ; then
        pid=$(lsof -ti:$port)
        echo -e "${GREEN}✅ $service_name${NC}"
        echo "   Port: $port | PID: $pid"
        echo "   URL:  $url"
    else
        echo -e "${RED}❌ $service_name${NC}"
        echo "   Port: $port (not running)"
    fi
    echo ""
}

check_service "Frontend (React)" 3000 "http://localhost:3000"
check_service "Backend (Node.js)" 5050 "http://localhost:5050/api/health"
check_service "STT Service (Python)" 8000 "http://localhost:8000/health"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
