#!/bin/bash

echo "🏥 Health Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check STT Service
if curl -s http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ STT Service: Healthy"
else
    echo "❌ STT Service: Down"
fi

# Check Backend
if curl -s http://localhost:5050/api/health > /dev/null 2>&1; then
    echo "✅ Backend: Healthy"
else
    echo "❌ Backend: Down"
fi

# Check Frontend
if curl -s http://localhost:3000 > /dev/null 2>&1; then
    echo "✅ Frontend: Healthy"
else
    echo "❌ Frontend: Down"
fi

# Check Database
if psql -U stt_user -d stt_database -c "SELECT 1" > /dev/null 2>&1; then
    echo "✅ Database: Healthy"
else
    echo "❌ Database: Down"
fi

# Check disk space
DISK_USAGE=$(df -h / | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt 90 ]; then
    echo "⚠️  Disk Space: ${DISK_USAGE}% (LOW!)"
else
    echo "✅ Disk Space: ${DISK_USAGE}%"
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
