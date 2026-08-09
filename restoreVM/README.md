# restoreVM.bash

A simple Bash script that restores KVM/libvirt virtual machines from the backups created by [`backupVM.bash`](../backupVM/README.md). It automatically detects any available `.qcow2.gz` backups, prompts you individually for each one, redefines the VM in libvirt from its saved XML (if present), and decompresses the disk image back into the libvirt images directory.

## Features

- **Auto-detects backups** — scans the backup directory for any `*.qcow2.gz` file, so it works with any VM name (not hardcoded to specific VMs).
- **Per-VM prompts** — asks `Restore VM <name>? (y|n)` for each backup found, so you can choose exactly which ones to restore in a single run.
- **XML-aware restore** — if a matching `<vm-name>.xml` definition exists in the backup folder, the VM is redefined in libvirt automatically; if it's missing, the script warns and still restores the disk image so you don't lose data.
- **Before/after VM listing** — runs `virsh list --all` before and after each `virsh define`, so you can confirm the definition actually took.
- **Live progress bar** — prints `#` characters while each disk restore is running, so you can see it's still working.
- **Root privilege check** — exits with an error if not run as root/sudo.
- **No-backups safeguard** — exits with an error if no `.qcow2.gz` backups are found.

## Requirements

- Linux system running libvirt/KVM
- Bash
- `gunzip`, `virsh`
- Root privileges (or `sudo`)
- Backups previously created by `backupVM.bash`, stored as `<vm-name>.qcow2.gz`
- Optionally, a matching `<vm-name>.xml` libvirt definition file for each backup, saved in the same backup directory (see **Notes** below)

## Installation

This script lives in the `restoreVM/` folder of the [Linux-System-Bash-Scripts](https://github.com/aabel3/Linux-System-Bash-Scripts) repository. Clone the repo and make the script executable:

```bash
git clone https://github.com/aabel3/Linux-System-Bash-Scripts.git
cd Linux-System-Bash-Scripts/restoreVM
chmod +x restoreVM.bash
```

## Configuration

Open `restoreVM.bash` and set these two variables to match your environment — they should match the paths used in `backupVM.bash`:

```bash
img_path="/var/lib/libvirt/images/"
backup_path="/home/username/backups/"
```

- `img_path` — directory where restored `.qcow2` images will be written. This should match the `img_path` used in `backupVM.bash`.
- `backup_path` — directory where `.qcow2.gz` backups (and their matching `.xml` definitions, if available) are read from.

## Usage

Run the script with root privileges:

```bash
sudo ./restoreVM.bash
```

You will see a welcome banner, followed by a prompt for each detected backup. If an XML definition is found for the VM:

```
Welcome to the Linux Virtual Machine restore script
#####################################################
Restore VM deb1? (y|n): y
Listing VMs before restore:
 Id   Name   State
--------------------
Defining VM deb1 from /home/username/backups/deb1.xml
Listing VMs after define:
 Id   Name   State
--------------------
 -    deb1   shut off
Restoring disk image for VM deb1
deb1 [########] done
deb1 RESTORE DONE
```

If no XML definition is found, the script warns and still restores the disk:

```
Restore VM deb2? (y|n): y
Listing VMs before restore:
 Id   Name   State
--------------------
WARNING: No XML backup found for deb2 (/home/username/backups/deb2.xml missing).
Skipping virsh define — this backup was made before XML backups were added.
The disk will still be restored below, but you must define deb2 manually, e.g.:
  virsh define /path/to/deb2.xml
Restoring disk image for VM deb2
deb2 [######] done
deb2 RESTORE DONE
```

Restored images are written to `img_path` as `<vm-name>.qcow2`.

## How It Works

1. Checks that the script is being run as root; exits if not.
2. Scans `backup_path` for all `.qcow2.gz` files and builds a list of available backups; exits if none are found.
3. Loops through the list and prompts `y`/`n` for each backup, re-prompting on invalid input.
4. For each backup answered `y`:
   - Lists current VMs with `virsh list --all`.
   - If `<vm-name>.xml` exists in `backup_path`, runs `virsh define` on it and lists VMs again to confirm.
   - If the XML is missing, prints a warning instead of failing, and notes that the VM will need to be defined manually.
   - Runs `gunzip` in the background to restore the disk image, displaying a `#` progress bar until it finishes.

## Notes

- `virsh define` only runs when a matching `<vm-name>.xml` file exists in `backup_path` — this is the libvirt domain definition, normally produced with `virsh dumpxml <vm-name> > <vm-name>.xml`. The current version of `backupVM.bash` does not generate this file automatically, so backups made with it so far will hit the "no XML backup found" warning path. Worth adding as an automatic step in `backupVM.bash` down the line so future backups restore fully unattended.
- Restoring overwrites any existing file at `${img_path}${vm}.qcow2` with the same name — double check you're not restoring over a VM image you meant to keep.
- Remember to update `img_path` and `backup_path` from their placeholder values before running.

## Author

Avraham (Avi) Abel — August 8, 2026
