# 📊 diskMonitor.bash

Shows how full the root partition is as an ASCII bar and warns when usage reaches a threshold.

## Features

- Bar chart of `/` usage
- Threshold as an optional argument (default 85%)
- Exit code 1 when usage is at or above the threshold, 0 otherwise, so cron can log or react
- Root check

## Requirements

- Linux with Bash, `df`, `awk`, `sed`
- Root privileges (`sudo`)

## Installation

```bash
git clone https://github.com/aabel3/Linux-System-Administrator-Bash-Scripts.git
cd Linux-System-Administrator-Bash-Scripts/diskMonitor
chmod +x diskMonitor.bash
```

## Usage

```bash
sudo ./diskMonitor.bash        # threshold 85%
sudo ./diskMonitor.bash 90     # threshold 90%
```

Example output:

```text
Linux Disk Space Monitor
########################

Disk usage for root@laptop: 
[############----------------------------] 30%

✅ CONGRATULATIONS: Your system is healthy. Disk usage is at: 30%.
```

## How It Works

1. `df /` plus `awk`/`sed` extract the usage percentage
2. `draw_bar` prints a 40-character bar (`#` used, `-` free)
3. Compares the usage with the threshold and exits 0 or 1

## Author

Avraham (Avi) Abel
