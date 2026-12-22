#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Save every /usr/src/linux-*/.config into KERNEL_CONFIG_DIR, archiving changed ones.

[ -r /etc/sysadmin-tools.conf ] && . /etc/sysadmin-tools.conf
KERNEL_SRC_DIR="$(dirname "${KERNEL_DIR:-/usr/src/linux}")"
DIR_CFG="${KERNEL_CONFIG_DIR:-/usr/src/config}"

cd "${KERNEL_SRC_DIR}" || exit 1
mkdir -p "${DIR_CFG}" || exit 1

ls -v linux-*/.config | while read -r ocf; do
  dcf="${DIR_CFG}/$(echo "${ocf}" | tr -d '/')"
  [ -f "${dcf}" ] && {
    diff "${ocf}" "${dcf}" &>/dev/null && {
      echo -e "${ocf}\talready saved, skipping."
      continue
    }
    echo -e "${ocf}\tchanged, moving old copy to history."
    mv "${dcf}" "${dcf%%.config}.$(date '+%Y%m%d_%H%M%S').config"
  }
  echo -e "${ocf}\tsaved in '${DIR_CFG}'."
  cp "${ocf}" "${dcf}"
done
