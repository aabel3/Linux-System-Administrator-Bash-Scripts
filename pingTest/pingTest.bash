#!/bin/bash
# pingTest.bash
# Purpose: Ping every host listed in /etc/hosts and report each one as online or offline
#
# Usage: sudo ./pingTest.bash
#
# Exit status: 0 = every host answered, 1 = at least one host is offline
#
# Author: Avraham Abel
# Date: July/28/2026

# Welcome splash screen
echo "Linux host and Virtual Machine ping test"
printf '#%.0s' {1..40}
printf "\n"

# Checking user if they are in sudo/root or not
if [ "$EUID" -ne 0 ] # only runs if using sudo or root
then
 echo "Error! You must run this script with root privileges. Please use sudo!" >&2
 exit 1
fi

# File to read (first argument, default /etc/hosts)
hosts_file="${1:-/etc/hosts}"

online=0
offline=0

# Read the hosts file one line at a time. addr = 1st column, host = 2nd column (the rest is ignored)
while read -r addr host _
do
    # Only look at lines that start with an IPv4 address (e.g. 192.168.245.10)
    # Regex breakdown: ([0-9]{1,3}\.){3}[0-9]{1,3} matches four number groups separated by dots
    if [[ "$addr" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]
    then
        # Send a single ping (-c1) and wait at most 2 seconds (-W2), suppress output
        if ping -c1 -W2 "$addr" > /dev/null
        then
            # Ping succeeded - host is reachable
            echo "✅ $host ($addr): online!"
            online=$((online + 1))
        else
            # Ping failed - host is unreachable
            echo "🚨 $host ($addr): offline..."
            offline=$((offline + 1))
        fi
    fi
done < "$hosts_file"   # Feed the hosts file into the while loop line by line

echo ""
echo "Result: ${online} online, ${offline} offline"
[ "$offline" -eq 0 ]
