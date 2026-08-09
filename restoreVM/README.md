# restoreVM.bash

A simple Bash script that restores KVM/libvirt virtual machines from the backups created by [`backupVM.bash`](../backupVM/README.md). It automatically detects any available `.qcow2.gz` backups, prompts you individually for each one, decompresses it back into the libvirt images directory, and redefines the VM in libvirt using its saved XML definition.

## Features

- **Auto-detects backups** — scans the backup directory for any `*.qcow2.gz` file, so it works with any VM name (not hardcoded to specific VMs).
- **Per-VM prompts** — asks `Restore VM <name>? (y|n)` for each backup found, so you can choose exactly which ones to restore in a single run.
- **Live progress bar** — prints `#` characters while each restore is running, so you can see it's still working.
- **Full restore** — decompresses the disk image back to the libvirt images directory **and** redefines the VM in libvirt from its saved XML.
- **Root privilege check** — exits with an error if not run as root/sudo.
- **No-backups safeguard** — exits with an error if no `.qcow2.gz` backups are found.

## Requirements

- Linux system running libvirt/KVM
- Bash
- `gunzip`, `virsh`
- Root privileges (or `sudo`)
- Backups previously created by `backupVM.bash`, stored as `<vm-name>.qcow2.gz`
- A matching `<vm-name>.xml` libvirt definition file for each backup, saved in the same backup directory (see **Notes** below)

## Installation

This script lives in the `restoreVM/` folder of the [Linux-System-Bash-Scripts](https://github.com/aabel3/Linux-System-Bash-Scripts) repository. Clone the repo and make the script executable:

```bash
git clone https://github.com/aabel3/Linux-System-Bash-Scripts.git
cd Linux-System-Bash-Scripts/restoreVM
chmod +x restoreVM.bash
```

## Configuration

The script currently points at these paths, matching the ones used in `backupVM.bash` — open `restoreVM.bash` and edit them if your environment is different:

```bash
img_path="/var/lib/libvirt/images/"
backup_path="/home/aabel/VirtualMachine-Backups/"
```

- `img_path` — directory where restored `.qcow2` images will be written. This should match the `img_path` used in `backupVM.bash`.
- `backup_path` — directory where `.qcow2.gz` backups (and their matching `.xml` definitions) are read from.

## Usage

Run the script with root privileges:

```bash
sudo ./restoreVM.bash
```

You will see a welcome banner, followed by a prompt for each detected backup:

```
KVM/Libvert virtual machine restoration
#######################################
Restore VM deb1? (y|n): y
Restoring VM deb1
deb1 [########] done
deb1 RESTORE DONE
Restore VM deb2? (y|n): n
Skipping VM deb2
```

Restored images are written to `img_path` as `<vm-name>.qcow2`, and the VM is redefined in libvirt so it shows up in `virsh list --all`.

## How It Works

1. Checks that the script is being run as root; exits if not.
2. Scans `backup_path` for all `.qcow2.gz` files and builds a list of available backups; exits if none are found.
3. Loops through the list and prompts `y`/`n` for each backup, re-prompting on invalid input.
4. For each backup answered `y`, runs `gunzip` in the background, displays a `#` progress bar until it finishes, then calls `virsh define` on the matching `.xml` file to re-register the VM with libvirt.

## Notes

- `virsh define` requires a `<vm-name>.xml` file to exist in `backup_path` alongside the `<vm-name>.qcow2.gz` backup — this is the libvirt domain definition, normally produced with `virsh dumpxml <vm-name> > <vm-name>.xml`. The current version of `backupVM.bash` does not generate this file automatically, so for now it needs to be created and placed in the backup directory manually before a restore will succeed. Worth adding as an automatic step in `backupVM.bash` down the line.
- Restoring overwrites any existing file at `${img_path}${vm}.qcow2` with the same name — double check you're not restoring over a VM image you meant to keep.

## Author

Avraham (Avi) Abel — August 8, 2026
