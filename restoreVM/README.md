# ♻️ restoreVM.bash

Restores KVM/libvirt VMs from the backups made by [backupVM](../backupVM/): re-defines the VM from its saved XML and unzips the disk image.

## Features

- Lists every `*.qcow2.gz` backup and asks y/n for each
- Runs `virsh define` from `<vm>.xml` when the XML backup exists, otherwise warns you to define the VM manually
- Refuses to touch a running VM
- Asks before replacing an image that already exists
- Progress bar while unzipping
- Root check, exit code 3 if no backups are found

## Requirements

- Ubuntu/Debian with KVM and libvirt (`virsh`)
- Root privileges (`sudo`)
- Backups created by `backupVM.bash`

## Installation

```bash
git clone https://github.com/aabel3/Linux-System-Administrator-Bash-Scripts.git
cd Linux-System-Administrator-Bash-Scripts/restoreVM
chmod +x restoreVM.bash
```

## Configuration

Use the same paths as backupVM:

| Variable | Default |
|---|---|
| `IMG_PATH` | `/var/lib/libvirt/images/` |
| `BACKUP_PATH` | `/home/aabel/VirtualMachine-Backups/` |

## Usage

```bash
sudo ./restoreVM.bash
```

Example output:

```text
KVM/Libvirt virtual machine restoration
#######################################
Restore VM deb1? (y|n): y
Defining VM deb1 from /home/aabel/VirtualMachine-Backups/deb1.xml
Restoring disk image for VM deb1
deb1 [##########] done
deb1 RESTORE DONE
```

## How It Works

1. Checks root and builds the backup list from `*.qcow2.gz`
2. Safety checks: VM not running, confirm before replacing an existing image
3. `virsh list --all`, `virsh define`, `virsh list --all` again
4. `gunzip < backup > image` in the background with a progress bar

## Author

Avraham (Avi) Abel
