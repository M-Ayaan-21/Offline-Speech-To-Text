#!/bin/bash
# Run this weekly to prevent disk space issues
cd ~/Desktop/offline-stt/db/offline-stt-system/logs
for log in *.log; do
    if [ -f "$log" ]; then
        mv "$log" "${log}.old"
        touch "$log"
    fi
done
echo "✅ Logs rotated"
