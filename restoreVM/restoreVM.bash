#!/bin/bash
# restoreVM.bash
# Purpose: Restore VM images and definitions from backups created by backupVM.bash
#
# Usage: sudo ./restoreVM.bash
#
# Author: Avraham (Avi) Abel
# Date: August/9/2026

# Welcome splash screen
echo "KVM/Libvirt virtual machine restoration"
printf '#%.0s' {1..39}
printf "\n"

# Checking user if they are in sudo/root or not
if [ "$EUID" -ne 0 ] # only runs if using sudo or root
then
 echo "Error! You must run this script with root privileges. Please use sudo!" >&2
 exit 1
fi

# Set variables for backup path and restore (destination) path
# NOTE: these should match the same paths used in backupVM.bash
img_path="${IMG_PATH:-/var/lib/libvirt/images/}"
backup_path="${BACKUP_PATH:-/home/aabel/VirtualMachine-Backups/}"

# Function: progress_bar
# Prints "#" characters at regular intervals while a background PID is running
# $1 = PID of the background process to watch
# $2 = label to show next to the bar
progress_bar () {
 pid=$1
 label=$2
 printf "%s [" "$label"
 while kill -0 "$pid" 2>/dev/null
 do
  printf "#"
  sleep 0.5
 done
 printf "] done\n"
}

# Function: restore_vm
# Mirrors the manual restore steps:
#   1) Safety checks (VM not running, ask before replacing an existing image)
#   2) List all VMs (before)
#   3) Define the VM from its saved "virsh dumpxml" backup (if present)
#   4) List all VMs (after) to confirm the definition took
#   5) Restore the disk image with gunzip, showing a progress bar
# $1 = vm name (without .qcow2.gz extension)
restore_vm () {
 vm=$1

 # Never overwrite the image of a running VM
 if [ "$(virsh domstate "${vm}" 2>/dev/null)" = "running" ]
 then
  echo "ERROR: ${vm} is running. Shut it down first. Skipping." >&2
  return
 fi

 # Ask before replacing an image that already exists
 if [ -f "${img_path}${vm}.qcow2" ]
 then
  read -p "${img_path}${vm}.qcow2 already exists and will be replaced. Continue? (y|n): " replace || return
  if [ "$replace" != "y" ]
  then
   echo "Skipping VM ${vm}"
   return
  fi
 fi

 echo "Listing VMs before restore:"
 virsh list --all

 if [ -f "${backup_path}${vm}.xml" ]
 then
  echo "Defining VM ${vm} from ${backup_path}${vm}.xml"
  virsh define "${backup_path}${vm}.xml"

  echo "Listing VMs after define:"
  virsh list --all
 else
  echo "WARNING: No XML backup found for ${vm} (${backup_path}${vm}.xml missing)." >&2
  echo "Skipping virsh define - this backup was made before XML backups were added." >&2
  echo "The disk will still be restored below, but you must define ${vm} manually, e.g.:" >&2
  echo "  virsh define /path/to/${vm}.xml" >&2
 fi

 echo "Restoring disk image for VM ${vm}"
 gunzip < "${backup_path}${vm}.qcow2.gz" > "${img_path}${vm}.qcow2" &
 gunzip_pid=$!
 progress_bar "$gunzip_pid" "${vm}"
 wait "$gunzip_pid"

 echo "${vm} RESTORE DONE"
}

# Build list of available backups from the backup directory (any name, *.qcow2.gz)
mapfile -t available_backups < <(cd "${backup_path}" 2>/dev/null && ls *.qcow2.gz 2>/dev/null | sed 's/\.qcow2\.gz$//')

if [ ${#available_backups[@]} -eq 0 ]
then
 echo "No VM backups found in ${backup_path}" >&2
 exit 3
fi

# Ask individually for each backup found in backup_path
for vm in "${available_backups[@]}"
do
 # "|| exit 1" stops the script if there is no keyboard
 read -p "Restore VM ${vm}? (y|n): " vmanswer || { echo; exit 1; }

 until [ "$vmanswer" = "y" ] || [ "$vmanswer" = "n" ]
 do
  read -p "Invalid Selection. Restore VM ${vm}? (y|n): " vmanswer || exit 1
 done

 if [ "$vmanswer" = "y" ]
 then
  restore_vm "$vm"
 else
  echo "Skipping VM ${vm}"
 fi
done
