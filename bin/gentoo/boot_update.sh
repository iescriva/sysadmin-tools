#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# List kernels in BOOT_DIR and point gnu_linux.{kernel,initrd} at the newest one.

# Messages: gettext (domain sysadmin-tools), English if missing
export TEXTDOMAIN=sysadmin-tools TEXTDOMAINDIR="${TEXTDOMAINDIR:-/usr/share/locale}"
. gettext.sh 2>/dev/null || { gettext() { printf '%s' "$1"; }; eval_gettext() { eval "printf '%s' \"$1\""; }; }
# Settings: the main file, then conf.d/*.conf in order (later wins)
for f in /etc/sysadmin-tools.conf /etc/sysadmin-tools.conf.d/*.conf; do [ -r "$f" ] && . "$f"; done
cd "${BOOT_DIR:-/boot}" || exit 1

shopt -s nullglob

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
[ -n "${kfile}" ] || { { gettext "No gentoo-*.kernel found."; echo; } >&2; exit 1; }

echo
eval_gettext "New active kernel: \$kfile"; echo
for kext in kernel initrd;
do
  ln -sf "${kfile}.${kext}" "gnu_linux.${kext}"
done
