# 💾 backupVM.bash

Backs up KVM/libvirt virtual machines: compresses each `.qcow2` image with gzip into a backup folder and saves the VM definition (`virsh dumpxml`) next to it.

## Features

- Lists every `.qcow2` image it finds and asks y/n for each VM, or backs up all of them with `--all` (for cron)
- Saves the VM's XML definition so [restoreVM](../restoreVM/) can re-define it
- Skips VMs that are running
- Creates the backup folder if it is missing
- Shows a progress bar while compressing
- Root check, exit code 3 if no images are found

## Requirements

- Ubuntu/Debian with KVM and libvirt (`virsh`)
- Root privileges (`sudo`)
- Enough free space in the backup folder

## Installation

```bash
git clone https://github.com/aabel3/Linux-System-Administrator-Bash-Scripts.git
cd Linux-System-Administrator-Bash-Scripts/backupVM
chmod +x backupVM.bash
```

## Configuration

| Variable | Default |
|---|---|
| `IMG_PATH` | `/var/lib/libvirt/images/` |
| `BACKUP_PATH` | `/home/aabel/VirtualMachine-Backups/` |

Override with `sudo IMG_PATH=... BACKUP_PATH=... ./backupVM.bash`.

## Usage

```bash
sudo ./backupVM.bash          # ask for each VM
sudo ./backupVM.bash --all    # back up every VM, no questions
```

Example output:

```text
KVM/Libvirt virtual machine backups
###################################
Would you like to backup VM deb1? (y/n): y
Backing up VM: deb1
deb1: XML definition saved
deb1 [##########] done
deb1: Backup successfully completed!
Would you like to backup VM webserver1? (y/n): n
Skipping over VM webserver1
```

## How It Works

1. Checks that the script runs as root
2. Builds the VM list from `*.qcow2` in `IMG_PATH`
3. For each chosen VM: skips it if running, runs `virsh dumpxml` to `<vm>.xml`, then `gzip < image > <vm>.qcow2.gz` in the background with a progress bar

The XML is only saved when the libvirt domain name matches the image file name.

## Author

Avraham (Avi) Abel
