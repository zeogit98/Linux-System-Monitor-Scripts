#!/bin/bash
# Simple System Monitor
# Easy version for discussion and demonstration

LOG_FILE="/tmp/simple_sysmonitor.log"
REFRESH=3

while true; do
    clear

    CPU=$(top -bn1 | awk -F'[, ]+' '/Cpu/ {print int(100 - $8)}')
    RAM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')
    RAM_USED=$(free -m | awk '/Mem:/ {print $3}')
    RAM_PERCENT=$(( RAM_USED * 100 / RAM_TOTAL ))
    DISK_PERCENT=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
    UPTIME=$(uptime -p | sed 's/up //')

    echo "======================================"
    echo "        Simple System Monitor"
    echo "        $(date '+%Y-%m-%d %H:%M:%S')"
    echo "======================================"

    echo "CPU Usage : ${CPU}%"
    echo "RAM Usage : ${RAM_PERCENT}% (${RAM_USED}MB / ${RAM_TOTAL}MB)"
    echo "Disk Usage: ${DISK_PERCENT}%"
    echo "Uptime    : ${UPTIME}"

    echo ""
    echo "Network:"
    if command -v ifconfig >/dev/null 2>&1; then
        ifconfig | awk '/^[a-zA-Z0-9]/ {iface=$1} /inet / {print iface, $2}' | head -5
    else
        ip -br addr | head -5
    fi

    echo ""
    echo "Alerts:"

    if [ "$CPU" -ge 90 ]; then
        echo "[CRITICAL] CPU usage is high: ${CPU}%"
        echo "$(date): CPU critical - ${CPU}%" >> "$LOG_FILE"
    elif [ "$CPU" -ge 70 ]; then
        echo "[WARNING] CPU usage is increasing: ${CPU}%"
        echo "$(date): CPU warning - ${CPU}%" >> "$LOG_FILE"
    fi

    if [ "$RAM_PERCENT" -ge 90 ]; then
        echo "[CRITICAL] RAM usage is high: ${RAM_PERCENT}%"
        echo "$(date): RAM critical - ${RAM_PERCENT}%" >> "$LOG_FILE"
    elif [ "$RAM_PERCENT" -ge 75 ]; then
        echo "[WARNING] RAM usage is increasing: ${RAM_PERCENT}%"
        echo "$(date): RAM warning - ${RAM_PERCENT}%" >> "$LOG_FILE"
    fi

    if [ "$DISK_PERCENT" -ge 95 ]; then
        echo "[CRITICAL] Disk is almost full: ${DISK_PERCENT}%"
        echo "$(date): Disk critical - ${DISK_PERCENT}%" >> "$LOG_FILE"
    elif [ "$DISK_PERCENT" -ge 80 ]; then
        echo "[WARNING] Disk usage is high: ${DISK_PERCENT}%"
        echo "$(date): Disk warning - ${DISK_PERCENT}%" >> "$LOG_FILE"
    fi

    if [ "$CPU" -lt 70 ] && [ "$RAM_PERCENT" -lt 75 ] && [ "$DISK_PERCENT" -lt 80 ]; then
        echo "All systems are normal."
    fi

    echo ""
    echo "Log file: $LOG_FILE"
    echo "Press Ctrl+C to stop."

    sleep "$REFRESH"
done
