# Configuration

All scripts source `/etc/sysadmin-tools.conf` if it exists. Every variable is optional.

| Variable | Default | Used by |
|---|---|---|
| `KERNEL_DIR` | `/usr/src/linux` | `kernel_make.sh`, `boot_new.sh`, `config.save.sh` (its parent dir) |
| `KERNEL_CONFIG_DIR` | `/usr/src/config` | `config.save.sh` |
| `KERNEL_LOG_DIR` | `/usr/src` | `kernel_make.sh` |
| `BOOT_DIR` | `/boot` | `boot_new.sh`, `boot_update.sh` |
| `DRACUT_TMPDIR` | `/var/tmp` | `boot_new.sh`, `gen-initrd.sh` |

`make install` never overwrites an existing config file. On Gentoo, the ebuild installs it under `CONFIG_PROTECT`, so changes go through `dispatch-conf`.

## Kernel naming

`boot_new.sh` expects `KERNEL_DIR` to be a symlink named `linux-<version>-gentoo[-rN]` (what `eselect kernel` creates) and produces:

- `/boot/gentoo-<version>[-rN].kernel`
- `/boot/gentoo-<version>[-rN].initrd`

`boot_update.sh` then links `gnu_linux.kernel` / `gnu_linux.initrd` to the highest version, so the bootloader entry never changes.

## Known limitations

- `boot_new.sh` copies `arch/x86/boot/bzImage`, so it only works on x86/amd64.
- `gen-initrd.sh` only prints commands, and its output name drops the `-rN` revision, unlike `boot_new.sh`.
