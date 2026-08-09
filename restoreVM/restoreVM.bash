#!/bin/bash
# restoreVM.bash
# Purpose: Restore VM images and definitions from backups created by backupVM.bash
#
# USAGE: ./restoreVM.bash
#
# Author: *** Avraham (Avi) Abel ***
# Date: *** August/8/2026 ***

echo "KVM/Libvert virtual machine restoration"
printf '#%.0s' {1..39}
printf "\n"

user=$(whoami)
if [ $user != "root" ] # only runs if using sudo or root
then
 echo "You must run this script with root privileges. Please use sudo" >&2
 exit 1
fi

# Set variables for backup path and restore (destination) path
# NOTE: these should match the same paths used in backupVM.bash
img_path="/var/lib/libvirt/images/"
backup_path="/home/aabel/VirtualMachine-Backups/"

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
# Runs gunzip on one VM backup in the background and shows the progress bar
# Then redefines the VM in libvirt using its saved "virsh dumpxml" backup
# $1 = vm name (without .qcow2.gz extension)
restore_vm () {
 vm=$1
 echo "Restoring VM ${vm}"
 gunzip < "${backup_path}${vm}.qcow2.gz" > "${img_path}${vm}.qcow2" &
 gunzip_pid=$!
 progress_bar "$gunzip_pid" "${vm}"
 wait "$gunzip_pid"

 virsh define "${backup_path}${vm}.xml"

 echo "${vm} RESTORE DONE"
}

# Build list of available backups from the backup directory (any name, *.qcow2.gz)
mapfile -t available_backups < <(cd "${backup_path}" && ls *.qcow2.gz 2>/dev/null | sed 's/\.qcow2\.gz$//')

if [ ${#available_backups[@]} -eq 0 ]
then
 echo "No VM backups have been found in ${backup_path}" >&2
 exit 3
fi

# Ask individually for each backup found in backup_path
for vm in "${available_backups[@]}"
do
 read -p "Restore VM ${vm}? (y|n): " vmanswer

 until [ "$vmanswer" = "y" ] || [ "$vmanswer" = "n" ]
 do
  read -p "Invalid Selection. Restore VM ${vm}? (y|n): " vmanswer
 done

 if [ "$vmanswer" = "y" ]
 then
  restore_vm "$vm"
 else
  echo "Skipping VM ${vm}"
 fi
done
