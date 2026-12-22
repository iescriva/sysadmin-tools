#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# List kernels in BOOT_DIR and point gnu_linux.{kernel,initrd} at the newest one.

[ -r /etc/sysadmin-tools.conf ] && . /etc/sysadmin-tools.conf
cd "${BOOT_DIR:-/boot}" || exit 1

function kernel_boot_list () {
  for kernel in gentoo-*.kernel
  do
    echo "${kernel%.kernel}"
  done | sort -V
}

cont=0
kernel_boot_list | while read -r kname
do
  printf "%02d: %s\n" "$((cont++))" "${kname}.kernel"
done

kfile="$( kernel_boot_list | tail -n1 )"

echo
echo "New active kernel: $kfile"
for kext in kernel initrd;
do
  ln -sf "${kfile}.${kext}" "gnu_linux.${kext}"
done
