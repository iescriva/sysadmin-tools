# Configuration

All scripts source `/etc/sysadmin-tools.conf`, then every `/etc/sysadmin-tools.conf.d/*.conf` in alphabetical order; a later file overrides an earlier one. Missing files are skipped and every variable is optional.

Put your settings in `conf.d` (for example `/etc/sysadmin-tools.conf.d/local.conf`) and leave the main file as shipped: updates then never ask you to merge anything.

| Variable | Default | Used by |
|---|---|---|
| `KERNEL_DIR` | `/usr/src/linux` | `kernel_make.sh`, `boot_new.sh`, `config.save.sh` (its parent dir) |
| `KERNEL_CONFIG_DIR` | `/usr/src/config` | `config.save.sh` |
| `KERNEL_LOG_DIR` | `/usr/src` | `kernel_make.sh` |
| `KERNEL_MODULE_REBUILD` | `1` | `kernel_make.sh`: runs `emerge -1v @module-rebuild` after `modules_install`; `0` skips it |
| `BOOT_DIR` | `/boot` | `boot_new.sh`, `boot_update.sh` |
| `DRACUT_TMPDIR` | `/var/tmp` | `boot_new.sh`, `gen-initrd.sh` |

`make install` never overwrites an existing main file and never touches `conf.d`. On Gentoo the main file is under `CONFIG_PROTECT`: if you edited it, a new version goes through `dispatch-conf`.

## Kernel naming

`boot_new.sh` expects `KERNEL_DIR` to be a symlink named `linux-<version>-gentoo[-rN]` (what `eselect kernel` creates) and produces:

- `/boot/gentoo-<version>[-rN].kernel`
- `/boot/gentoo-<version>[-rN].initrd`

`boot_update.sh` then links `gnu_linux.kernel` / `gnu_linux.initrd` to the highest version, so the bootloader entry never changes.

## Known limitations

- `boot_new.sh` copies `arch/x86/boot/bzImage`, so it only works on x86/amd64.
- `gen-initrd.sh` only prints commands, and its output name drops the `-rN` revision, unlike `boot_new.sh`.
