#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Print the dracut command to regenerate the initrd of every installed kernel (dry run).

[ -r /etc/sysadmin-tools.conf ] && . /etc/sysadmin-tools.conf
tmpdir="${DRACUT_TMPDIR:-/var/tmp}"

for dir in /lib/modules/*/
do
  modules_dir="$(basename "${dir}")"
  version="$(echo "$modules_dir" | sed -r 's/(.*)-gentoo.*/\1/')"

  echo "Generating initrd for version: $version"
  echo dracut --force --xz --fstab -N --tmpdir="${tmpdir}" -v "gentoo-${version}.initrd" "${modules_dir}"
done
