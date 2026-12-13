# 🩺 systemHealth.bash

Prints a quick system health report and appends it to a log file.

## Features

- Date, host name, kernel and uptime
- CPU load average, memory and root disk usage
- Top 5 processes by CPU and by memory
- Logged-in users
- Report is shown on screen and appended to a log file (folder is created if missing)
- Root check

## Requirements

- Linux with Bash, `uptime`, `free`, `df`, `ps`, `who`
- Root privileges (`sudo`)

## Installation

```bash
git clone https://github.com/aabel3/Linux-System-Administrator-Bash-Scripts.git
cd Linux-System-Administrator-Bash-Scripts/systemHealth
chmod +x systemHealth.bash
```

## Configuration

| Variable | Default |
|---|---|
| `REPORT_FILE` | `/home/aabel/Scripts/logs/systemReports` |

Override with `sudo REPORT_FILE=/tmp/report ./systemHealth.bash`.

## Usage

```bash
sudo ./systemHealth.bash
```

Example output:

```text
System Health Report
###################################
Generated on: Fri Dec 11 00:00:01 EST 2026
Host Name   : laptop
Kernel      : 6.8.0-generic
Uptime      : up 3 days, 4 hours
--------------------------------------
CPU Load Average:
 0.42, 0.38, 0.35
...
Report saved to: /home/aabel/Scripts/logs/systemReports
```

## How It Works

The report is a group of commands piped into `tee -a`, so it prints on screen and is appended to the report file at the same time.

## Author

Avraham (Avi) Abel
