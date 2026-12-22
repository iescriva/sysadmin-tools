#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Save every /usr/src/linux-*/.config into KERNEL_CONFIG_DIR, archiving changed ones.

# Messages: gettext (domain sysadmin-tools), English if missing
export TEXTDOMAIN=sysadmin-tools TEXTDOMAINDIR="${TEXTDOMAINDIR:-/usr/share/locale}"
. gettext.sh 2>/dev/null || { gettext() { printf '%s' "$1"; }; eval_gettext() { eval "printf '%s' \"$1\""; }; }
# Settings: the main file, then conf.d/*.conf in order (later wins)
for f in /etc/sysadmin-tools.conf /etc/sysadmin-tools.conf.d/*.conf; do [ -r "$f" ] && . "$f"; done
KERNEL_SRC_DIR="$(dirname "${KERNEL_DIR:-/usr/src/linux}")"
DIR_CFG="${KERNEL_CONFIG_DIR:-/usr/src/config}"

cd "${KERNEL_SRC_DIR}" || exit 1
mkdir -p "${DIR_CFG}" || exit 1

ls -v linux-*/.config | while read -r ocf; do
  dcf="${DIR_CFG}/$(echo "${ocf}" | tr -d '/')"
  [ -f "${dcf}" ] && {
    diff "${ocf}" "${dcf}" &>/dev/null && {
      printf '%s\t%s\n' "${ocf}" "$(gettext "already saved, skipping.")"
      continue
    }
    printf '%s\t%s\n' "${ocf}" "$(gettext "changed, moving old copy to history.")"
    mv "${dcf}" "${dcf%%.config}.$(date '+%Y%m%d_%H%M%S').config"
  }
  printf '%s\t%s\n' "${ocf}" "$(eval_gettext "saved in '\${DIR_CFG}'.")"
  cp "${ocf}" "${dcf}"
done
