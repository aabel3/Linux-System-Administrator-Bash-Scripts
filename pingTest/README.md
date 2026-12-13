# 📡 pingTest.bash

Pings every IPv4 host listed in `/etc/hosts` and reports each one as online or offline.

## Features

- Uses `/etc/hosts`, so there is no separate host list to maintain (or pass another file as the first argument)
- Only lines that start with an IPv4 address are tested; comments and IPv6 entries are skipped
- One ping per host with a 2 second timeout
- Summary line and exit code 1 if any host is offline
- Root check

## Requirements

- Linux with Bash and `ping` (`iputils-ping`)
- Root privileges (`sudo`)

## Installation

```bash
git clone https://github.com/aabel3/Linux-System-Administrator-Bash-Scripts.git
cd Linux-System-Administrator-Bash-Scripts/pingTest
chmod +x pingTest.bash
```

## Usage

```bash
sudo ./pingTest.bash
sudo ./pingTest.bash /path/to/other-hosts-file
```

Example output:

```text
Linux host and Virtual Machine ping test
########################################
✅ localhost (127.0.0.1): online!
✅ webserver1 (192.168.122.10): online!
🚨 deb2 (192.168.122.11): offline...

Result: 2 online, 1 offline
```

## How It Works

1. `while read -r addr host _` splits each line into address and host name
2. A regular expression keeps only IPv4 addresses
3. `ping -c1 -W2` tests each one and the result is counted

Note: `127.0.0.1 localhost` is also pinged because it is an IPv4 entry.

## Author

Avraham (Avi) Abel
