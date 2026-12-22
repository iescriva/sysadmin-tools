#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Print the dracut command to regenerate the initrd of every installed kernel (dry run).

# Messages: gettext (domain sysadmin-tools), English if missing
export TEXTDOMAIN=sysadmin-tools TEXTDOMAINDIR="${TEXTDOMAINDIR:-/usr/share/locale}"
. gettext.sh 2>/dev/null || { gettext() { printf '%s' "$1"; }; eval_gettext() { eval "printf '%s' \"$1\""; }; }
# Settings: the main file, then conf.d/*.conf in order (later wins)
for f in /etc/sysadmin-tools.conf /etc/sysadmin-tools.conf.d/*.conf; do [ -r "$f" ] && . "$f"; done
tmpdir="${DRACUT_TMPDIR:-/var/tmp}"

for dir in /lib/modules/*/
do
  modules_dir="$(basename "${dir}")"
  version="$(echo "$modules_dir" | sed -r 's/(.*)-gentoo.*/\1/')"

  eval_gettext "Generating initrd for version: \$version"; echo
  echo dracut --force --xz --fstab -N --tmpdir="${tmpdir}" -v "gentoo-${version}.initrd" "${modules_dir}"
done
