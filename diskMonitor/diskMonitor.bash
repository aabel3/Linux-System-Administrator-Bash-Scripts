#!/bin/bash
# diskMonitor.bash
# Purpose: Monitor root partition disk space and alert if usage is critically high
#
# Usage: sudo ./diskMonitor.bash [threshold-percent]
# Example: sudo ./diskMonitor.bash 90
#
# Exit status: 0 = usage below the threshold, 1 = usage at or above the threshold
#
# Author: Avraham (Avi) Abel
# Date: July/27/2026

# Welcome splash screen
echo "Linux Disk Space Monitor"
printf '#%.0s' {1..24}
printf "\n"

# Checking if user is running as root/sudo
if [ "$EUID" -ne 0 ]  # only runs if using sudo or root
then
    echo "Error! You must run this script with root privileges. Please use sudo!" >&2
    exit 1
fi

# Threshold in percent (first argument, default 85)
THRESHOLD="${1:-85}"
CURRENT_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')

# Draws a simple ASCII bar chart of disk usage
draw_bar() {
    local percent=$1
    local width=40
    local filled=$(( percent * width / 100 ))
    local empty=$(( width - filled ))
    printf "["
    for ((i = 0; i < filled; i++)); do printf '#'; done
    for ((i = 0; i < empty; i++)); do printf '-'; done
    printf "] %s%%\n" "$percent"
}

echo ""
echo "Disk usage for $(whoami)@$(hostname): "
draw_bar "$CURRENT_USAGE"
echo ""

# If threshold is exceeded, then warn the user
if [ "$CURRENT_USAGE" -ge "$THRESHOLD" ]; then
    echo "🚨 WARNING: Root partition space is critically low!"
    echo "Current usage is at: ${CURRENT_USAGE}% (Threshold: ${THRESHOLD}%)."
    exit 1

# If threshold is not exceeded, then all systems are go
else
    echo "✅ CONGRATULATIONS: Your system is healthy. Disk usage is at: ${CURRENT_USAGE}%."
fi
