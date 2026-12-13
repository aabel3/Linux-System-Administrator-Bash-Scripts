# 🐧 Linux System Administrator Bash Scripts

![Bash](https://img.shields.io/badge/Bash-5.x-4EAA25?logo=gnubash&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white)
![KVM](https://img.shields.io/badge/KVM-libvirt-informational)

A growing collection of Bash scripts that I write and use to administer my own Ubuntu ThinkPad: KVM/libvirt VM backups and restores, disk space alerts, host reachability checks and system health reports.

**Last updated:** December 13, 2026

---

## 📚 Project Objectives

- Automate the repetitive admin jobs on my laptop and its virtual machines
- Keep every script simple, commented and readable
- Make the scripts safe to run by hand or from cron
- Keep adding new scripts as I write them

---

## 📂 Repository Layout

```text
Linux-System-Administrator-Bash-Scripts/
├── README.md
├── .gitignore
├── cron/
│   └── crontab.example
├── backupVM/
│   ├── backupVM.bash
│   └── README.md
├── restoreVM/
│   ├── restoreVM.bash
│   └── README.md
├── diskMonitor/
│   ├── diskMonitor.bash
│   └── README.md
├── pingTest/
│   ├── pingTest.bash
│   └── README.md
└── systemHealth/
    ├── systemHealth.bash
    └── README.md
```

Every script lives in its own folder with exactly one script and one matching README.

---

## 🧰 Scripts

| Script | What it does | Usage |
|---|---|---|
| [backupVM](backupVM/) | Compresses KVM/libvirt VM images (and saves their XML definitions) to a backup folder | `sudo ./backupVM.bash [--all]` |
| [restoreVM](restoreVM/) | Restores VM images and definitions from those backups | `sudo ./restoreVM.bash` |
| [diskMonitor](diskMonitor/) | Draws a usage bar for `/` and warns above a threshold | `sudo ./diskMonitor.bash [threshold]` |
| [pingTest](pingTest/) | Pings every IPv4 host in `/etc/hosts` | `sudo ./pingTest.bash [hosts-file]` |
| [systemHealth](systemHealth/) | Prints and logs uptime, load, memory, disk, top processes and logged-in users | `sudo ./systemHealth.bash` |

---

## ⚙️ Setup

```bash
git clone https://github.com/aabel3/Linux-System-Administrator-Bash-Scripts.git
cd Linux-System-Administrator-Bash-Scripts
chmod +x */*.bash
```

Run any script with `sudo`, for example:

```bash
sudo ./diskMonitor/diskMonitor.bash
```

---

## 🧰 Requirements

- Ubuntu (or another Debian-based Linux) with Bash
- Root privileges (`sudo`)
- `qemu-kvm` and `libvirt-clients` (for `virsh`) for the VM scripts
- `iputils-ping` for pingTest
- Standard tools: `gzip`, `df`, `awk`, `free`, `ps`, `who`

---

## 🖥️ Configuration

The paths used by the scripts are set in variables near the top of each script and can be overridden without editing the file:

| Variable | Used by | Default |
|---|---|---|
| `IMG_PATH` | backupVM, restoreVM | `/var/lib/libvirt/images/` |
| `BACKUP_PATH` | backupVM, restoreVM | `/home/aabel/VirtualMachine-Backups/` |
| `REPORT_FILE` | systemHealth | `/home/aabel/Scripts/logs/systemReports` |

Example: `sudo IMG_PATH=/data/images/ BACKUP_PATH=/mnt/backup/ ./backupVM/backupVM.bash --all`

---

## ⏰ Scheduling with Cron

[`cron/crontab.example`](cron/crontab.example) shows the schedule I use: daily apt upgrade at 3 AM, disk check at midnight and noon, VM backup at 2 AM on Sundays and a system health report every Friday at midnight. Copy the lines you want into `sudo crontab -e`.

---

## 🔍 Conventions

- Header comment block with purpose, usage, author and date
- Welcome splash banner
- Root check that prints errors to stderr (`>&2`) and exits with a non-zero code
- A comment above each section or command
- Exit status 0 means success, non-zero means a problem, so cron and other scripts can react

---

## 🔐 Security Notes

- Scripts must run as root, so read a script before you run it
- VM images and backups are ignored by `.gitignore` and must never be committed
- Do not run backupVM or restoreVM against a running VM; both scripts skip running VMs

---

## 👤 Author

Avraham (Avi) Abel — [GitHub](https://github.com/aabel3)
