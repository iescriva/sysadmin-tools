#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build and install the kernel in KERNEL_DIR with half the cores, rebuild external modules, then run boot_new.sh.

# Make the exit code of the blocks the real one
set +m
shopt -s lastpipe

# Messages: gettext (domain sysadmin-tools), English if missing
export TEXTDOMAIN=sysadmin-tools TEXTDOMAINDIR="${TEXTDOMAINDIR:-/usr/share/locale}"
. gettext.sh 2>/dev/null || { gettext() { printf '%s' "$1"; }; eval_gettext() { eval "printf '%s' \"$1\""; }; }
# Settings: the main file, then conf.d/*.conf in order (later wins)
for f in /etc/sysadmin-tools.conf /etc/sysadmin-tools.conf.d/*.conf; do [ -r "$f" ] && . "$f"; done
KERNEL_DIR="${KERNEL_DIR:-/usr/src/linux}"
LOG_DIR="${KERNEL_LOG_DIR:-/usr/src}"
MODULE_REBUILD="${KERNEL_MODULE_REBUILD:-1}"

SH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FL_LOG="${LOG_DIR}/$(basename "${0}")"

CORES_TOTAL=$(nproc)
CORES_USED=$(( CORES_TOTAL / 2 ))
[[ $CORES_USED -lt 1 ]] && CORES_USED=1

echo "[-] $(eval_gettext "Using \${CORES_USED} of \${CORES_TOTAL} available cores.")"

time (
  cd "${KERNEL_DIR}" || exit 1
  time make -j"${CORES_USED}" bzImage || exit 2
  time make -j"${CORES_USED}" modules || exit 3
  time make -j"${CORES_USED}" modules_install || exit 4
  if [ "${MODULE_REBUILD}" = 1 ]; then time emerge -1v --nospinner @module-rebuild || exit 5; fi
  time "${SH_DIR}/boot_new.sh"
) > >(tee "${FL_LOG}.std.log") 2> >(tee "${FL_LOG}.err.log" >&2)

EXIT_CODE=$?
echo "[-] $(eval_gettext "Finished with exit code: \${EXIT_CODE}")"
exit ${EXIT_CODE}
