#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copy the freshly built kernel to BOOT_DIR and generate its initrd with dracut.

# Messages: gettext (domain sysadmin-tools), English if missing
export TEXTDOMAIN=sysadmin-tools TEXTDOMAINDIR="${TEXTDOMAINDIR:-/usr/share/locale}"
. gettext.sh 2>/dev/null || { gettext() { printf '%s' "$1"; }; eval_gettext() { eval "printf '%s' \"$1\""; }; }
# Settings: the main file, then conf.d/*.conf in order (later wins)
for f in /etc/sysadmin-tools.conf /etc/sysadmin-tools.conf.d/*.conf; do [ -r "$f" ] && . "$f"; done
krndir="${KERNEL_DIR:-/usr/src/linux}"
bootdir="${BOOT_DIR:-/boot}"
tmpdir="${DRACUT_TMPDIR:-/var/tmp}"

lnxVer="$( readlink "${krndir}" | sed -r 's/^linux-(.*)-gentoo(-r[0-9]{1,}|)$/\1/' )"
lnxRvr="$( readlink "${krndir}" | sed -r 's/^linux-(.*)-gentoo(-r[0-9]{1,}|)$/\2/' )"
[ -n "${lnxVer}" ] || { { eval_gettext "Cannot read kernel version from '\${krndir}'."; echo; } >&2; exit 1; }
lnxnam="gentoo-${lnxVer}${lnxRvr}"
kname="${bootdir}/${lnxnam}.kernel"
iname="${bootdir}/${lnxnam}.initrd"

ts="$(date '+%Y%m%d_%H%M%S')"

[ -f "${kname}" ] && mv "${kname}" "${kname}.${ts}"
[ -f "${iname}" ] && mv "${iname}" "${iname}.${ts}"

echo "cp reflink '${krndir}/arch/x86/boot/bzImage' -> '${kname}'"
cp -v --reflink=always "${krndir}/arch/x86/boot/bzImage" "${kname}" || {
  gettext "cp reflink failed. Doing a full copy."; echo
  cp -v "${krndir}/arch/x86/boot/bzImage" "${kname}"
}
echo
sleep 1

echo "dracut --force --xz --fstab -N --tmpdir='${tmpdir}' '${iname}' '${lnxVer}-gentoo${lnxRvr}'"
dracut --force --xz --fstab -N --tmpdir="${tmpdir}" "${iname}" "${lnxVer}-gentoo${lnxRvr}"
