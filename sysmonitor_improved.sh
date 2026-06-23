#!/bin/bash
# =========================================================
#   System Resource & Health Monitoring Dashboard
#   Improved Version
#
#   Usage:
#     chmod +x sysmonitor_improved.sh
#     ./sysmonitor_improved.sh
#     ./sysmonitor_improved.sh --log
#
#   What it checks:
#     CPU usage
#     RAM usage
#     Disk usage
#     Uptime
#     Network interfaces
#     Important services
#     Alerts and logging
# =========================================================

LOG_FILE="/tmp/sysmonitor.log"
REFRESH=3

RED="\033[91m"
GREEN="\033[92m"
YELLOW="\033[93m"
CYAN="\033[96m"
BOLD="\033[1m"
DIM="\033[2m"
GRAY="\033[90m"
RESET="\033[0m"

SERVICES="sshd cron"

log_alert() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$1] $2" >> "$LOG_FILE"
}

get_cpu() {
    CPU=$(top -bn1 | awk -F'[, ]+' '/Cpu/ {print int(100 - $8)}')

    if ! [[ "$CPU" =~ ^[0-9]+$ ]]; then
        CPU=0
    fi
}

get_ram() {
    TOTAL=$(free -m | awk '/Mem:/ {print $2}')
    USED=$(free -m | awk '/Mem:/ {print $3}')
    FREE=$(free -m | awk '/Mem:/ {print $4}')

    if [ "$TOTAL" -gt 0 ] 2>/dev/null; then
        RAM_PCT=$(( USED * 100 / TOTAL ))
    else
        RAM_PCT=0
    fi
}

get_disk() {
    DISK_INFO=$(df -h / | awk 'NR==2 {print "Size: "$2" | Used: "$3" | Free: "$4" | Usage: "$5}')
    DISK_PCT=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

    if ! [[ "$DISK_PCT" =~ ^[0-9]+$ ]]; then
        DISK_PCT=0
    fi
}

get_uptime() {
    UPTIME=$(uptime -p 2>/dev/null | sed 's/up //')

    if [ -z "$UPTIME" ]; then
        UPTIME=$(uptime)
    fi
}

get_network() {
    if command -v ifconfig >/dev/null 2>&1; then
        NET=$(ifconfig | awk '
            /^[a-zA-Z0-9]/ {iface=$1}
            /inet / {print iface " UP " $2}
        ' | head -5)
    else
        NET=$(ip -br addr 2>/dev/null | awk '{print $1, $2, $3}' | head -5)
    fi

    if [ -z "$NET" ]; then
        NET="No active network information found"
    fi
}

check_services() {
    SVC_RESULT=""

    for svc in $SERVICES; do
        if systemctl is-active --quiet "$svc" 2>/dev/null; then
            SVC_RESULT+="${GREEN}● ${svc} is running${RESET}\n"
        else
            SVC_RESULT+="${RED}✗ ${svc} is stopped${RESET}\n"
            log_alert "WARNING" "Service $svc is not running"
        fi
    done
}

draw_bar() {
    local val=$1
    local warn=$2
    local crit=$3
    local width=30
    local filled=$(( val * width / 100 ))
    local empty=$(( width - filled ))
    local col="$GREEN"

    if [ "$val" -ge "$crit" ] 2>/dev/null; then
        col="$RED"
    elif [ "$val" -ge "$warn" ] 2>/dev/null; then
        col="$YELLOW"
    fi

    printf "${col}"
    for i in $(seq 1 "$filled"); do printf "█"; done

    printf "${DIM}${GRAY}"
    for i in $(seq 1 "$empty"); do printf "░"; done

    printf "${RESET} ${col}${BOLD}${val}%%${RESET}"
}

check_alerts() {
    ALERTS=""

    if [ "$CPU" -ge 90 ] 2>/dev/null; then
        ALERTS+="${RED}[CRITICAL] CPU usage is ${CPU}%${RESET}\n"
        log_alert "CRITICAL" "CPU usage is ${CPU}%"
    elif [ "$CPU" -ge 70 ] 2>/dev/null; then
        ALERTS+="${YELLOW}[WARNING] CPU usage is ${CPU}%${RESET}\n"
        log_alert "WARNING" "CPU usage is ${CPU}%"
    fi

    if [ "$RAM_PCT" -ge 90 ] 2>/dev/null; then
        ALERTS+="${RED}[CRITICAL] RAM usage is ${RAM_PCT}%${RESET}\n"
        log_alert "CRITICAL" "RAM usage is ${RAM_PCT}%"
    elif [ "$RAM_PCT" -ge 75 ] 2>/dev/null; then
        ALERTS+="${YELLOW}[WARNING] RAM usage is ${RAM_PCT}%${RESET}\n"
        log_alert "WARNING" "RAM usage is ${RAM_PCT}%"
    fi

    if [ "$DISK_PCT" -ge 95 ] 2>/dev/null; then
        ALERTS+="${RED}[CRITICAL] Disk usage is ${DISK_PCT}%${RESET}\n"
        log_alert "CRITICAL" "Disk usage is ${DISK_PCT}%"
    elif [ "$DISK_PCT" -ge 80 ] 2>/dev/null; then
        ALERTS+="${YELLOW}[WARNING] Disk usage is ${DISK_PCT}%${RESET}\n"
        log_alert "WARNING" "Disk usage is ${DISK_PCT}%"
    fi
}

render_dashboard() {
    clear

    echo -e "${BOLD}${CYAN}====================================================${RESET}"
    echo -e "${BOLD}${CYAN}        System Resource & Health Monitor${RESET}"
    echo -e "${BOLD}${CYAN}        $(date '+%Y-%m-%d %H:%M:%S')${RESET}"
    echo -e "${BOLD}${CYAN}====================================================${RESET}"

    echo ""
    if [ -z "$ALERTS" ]; then
        echo -e "  ${GREEN}${BOLD}✔ All systems are operating normally${RESET}"
    else
        echo -e "$ALERTS"
    fi

    echo ""
    echo -e "${BOLD}${CYAN}── CPU ───────────────────────────────────────────${RESET}"
    printf "  Usage : "
    draw_bar "$CPU" 70 90
    echo ""
    echo -e "  Uptime: ${CYAN}${UPTIME}${RESET}"

    echo ""
    echo -e "${BOLD}${CYAN}── MEMORY ────────────────────────────────────────${RESET}"
    printf "  Usage : "
    draw_bar "$RAM_PCT" 75 90
    echo ""
    echo -e "  Used  : ${USED} MB / ${TOTAL} MB  |  Free: ${FREE} MB"

    echo ""
    echo -e "${BOLD}${CYAN}── DISK ROOT PARTITION / ─────────────────────────${RESET}"
    printf "  Usage : "
    draw_bar "$DISK_PCT" 80 95
    echo ""
    echo -e "  Info  : ${DISK_INFO}"

    echo ""
    echo -e "${BOLD}${CYAN}── NETWORK ───────────────────────────────────────${RESET}"
    echo -e "$NET" | while read -r line; do
        echo -e "  ${CYAN}${line}${RESET}"
    done

    echo ""
    echo -e "${BOLD}${CYAN}── SERVICES ──────────────────────────────────────${RESET}"
    echo -e "$SVC_RESULT"

    echo -e "${CYAN}====================================================${RESET}"
    echo -e "  Log file: ${LOG_FILE}"
    echo -e "  Press Ctrl+C to stop"
}

collect_data() {
    get_cpu
    get_ram
    get_disk
    get_uptime
    get_network
    check_services
    check_alerts
}

run_log_mode() {
    echo "Logging alerts to ${LOG_FILE} every ${REFRESH} seconds. Press Ctrl+C to stop."

    while true; do
        collect_data
        sleep "$REFRESH"
    done
}

trap 'clear; echo -e "\n${CYAN}Monitor stopped. Log file: ${LOG_FILE}${RESET}\n"; exit 0' INT TERM

touch "$LOG_FILE" 2>/dev/null || LOG_FILE="/tmp/sysmonitor_$$.log"
echo "=== Monitor started at $(date) ===" >> "$LOG_FILE"

if [ "$1" = "--log" ]; then
    run_log_mode
    exit 0
fi

while true; do
    collect_data
    render_dashboard
    sleep "$REFRESH"
done
