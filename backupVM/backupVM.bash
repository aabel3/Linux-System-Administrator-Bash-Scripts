#!/bin/bash
# backupVM.bash
# Purpose: Backup KVM/libvirt VM images (compressed .qcow2.gz) and their XML definitions
#
# Usage: sudo ./backupVM.bash          (asks y/n for each VM)
#        sudo ./backupVM.bash --all    (backs up every VM, no questions - for cron)
#
# Author: Avraham (Avi) Abel
# Date: July/27/2026

# Welcome splash screen
echo "KVM/Libvirt virtual machine backups"
printf '#%.0s' {1..35}
printf "\n"

# Checking user if they are in sudo/root or not
if [ "$EUID" -ne 0 ] # only runs if using sudo or root
then
 echo "Error! You must run this script with root privileges. Please use sudo!" >&2
 exit 1
fi

# Set variables for source path and backup path (can be overridden: IMG_PATH=... BACKUP_PATH=... sudo -E ./backupVM.bash)
img_path="${IMG_PATH:-/var/lib/libvirt/images/}"
backup_path="${BACKUP_PATH:-/home/aabel/VirtualMachine-Backups/}"

# Mode: "--all" skips the y/n questions so the script can run from cron
mode="${1:-ask}"

# Make sure the backup folder exists
mkdir -p "${backup_path}"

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

# Function: backup_vm
# Saves the VM definition (XML) and runs gzip on the VM image in the background
# $1 = vm name (without .qcow2 extension)
backup_vm () {
 vm=$1

 # A running VM is writing to its image, so the copy could be inconsistent. Skip it.
 if command -v virsh >/dev/null && [ "$(virsh domstate "${vm}" 2>/dev/null)" = "running" ]
 then
  echo "WARNING: ${vm} is running. Shut it down first. Skipping." >&2
  return
 fi

 echo "Backing up VM: ${vm}"

 # Save the VM definition next to the image (only works if the libvirt name matches the file name)
 if command -v virsh >/dev/null && virsh dumpxml "${vm}" > "${backup_path}${vm}.xml" 2>/dev/null
 then
  echo "${vm}: XML definition saved"
 else
  rm -f "${backup_path}${vm}.xml"
  echo "WARNING: could not save the XML definition for ${vm}" >&2
 fi

 gzip < "${img_path}${vm}.qcow2" > "${backup_path}${vm}.qcow2.gz" &
 gzip_pid=$!
 progress_bar "$gzip_pid" "${vm}"
 wait "$gzip_pid"
 echo "${vm}: Backup successfully completed!"
}

# Build list of available VMs from the images directory (any name, *.qcow2)
mapfile -t available_vms < <(cd "${img_path}" 2>/dev/null && ls *.qcow2 2>/dev/null | sed 's/\.qcow2$//')

if [ ${#available_vms[@]} -eq 0 ]
then
 echo "No VM images found in: ${img_path}" >&2
 exit 3
fi

# Ask individually for each VM found in img_path (or back up all of them with --all)
for vm in "${available_vms[@]}"
do
 if [ "$mode" = "--all" ]
 then
  vmanswer="y"
 else
  # "|| exit 1" stops the script if there is no keyboard (for example under cron without --all)
  read -p "Would you like to backup VM ${vm}? (y/n): " vmanswer || { echo; echo "No input. Use --all for unattended runs." >&2; exit 1; }

  until [ "$vmanswer" = "y" ] || [ "$vmanswer" = "n" ]
  do
   read -p "Invalid Selection. Backup VM: ${vm}? (y/n): " vmanswer || exit 1
  done
 fi

 # User inputs y = backup is being run
 # User inputs n = backup is not run and overly done
 if [ "$vmanswer" = "y" ]
 then
  backup_vm "$vm"
 else
  echo "Skipping over VM ${vm}"
 fi
done
