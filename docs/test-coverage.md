# Test coverage

Tests run against a fake tree (`KERNEL_DIR`, `BOOT_DIR`, etc. set via environment, `dracut`/`make` replaced by bash functions). Nothing touched the real `/boot` or `/usr/src`.

| Date | Target | Scenario | Values tried | Result |
|---|---|---|---|---|
| 2026-10-12 | `make check` | `bash -n` on all scripts | all `bin/**/*.sh` | OK (shellcheck not installed) |
| 2026-10-12 | `make install` | Install layout | `GENTOO=1 PREFIX=/usr`; `GENTOO=0` (default prefix); auto-detect on Gentoo | OK; empty script list bug found and fixed |
| 2026-10-12 | `make install` | Existing config kept | reinstall over modified `/etc/sysadmin-tools.conf` | OK |
| 2026-10-12 | `make uninstall` | Removes scripts | after auto install | OK |
| 2026-10-12 | `config.save.sh` | First save / unchanged / changed | kernels `6.18.40-gentoo`, `6.18.41-gentoo-r1` | OK; changed copy archived with timestamp |
| 2026-10-12 | `boot_new.sh` | Kernel name with and without revision | `linux-6.18.41-gentoo-r1`, `linux-6.18.40-gentoo` | OK → `gentoo-6.18.41-r1.*`, `gentoo-6.18.40.*` |
| 2026-10-12 | `boot_new.sh` | Second run archives previous files | same kernel twice | OK (`.YYYYMMDD_HHMMSS` suffix) |
| 2026-10-12 | `boot_new.sh` | Reflink fallback | `/tmp` (no reflink) | OK, full copy |
| 2026-10-12 | `boot_new.sh` | Invalid `KERNEL_DIR` | non-existent path | OK, exit 1 |
| 2026-10-12 | `boot_update.sh` | Picks highest version | `6.18.9`, `6.18.41-r1` | OK → `6.18.41-r1` |
| 2026-10-12 | `kernel_make.sh` | Exit codes and final message | success; fail at `bzImage`/`modules`/`modules_install` | 0/2/3/4, message always printed (fixed: was skipped on failure) |
| 2026-10-12 | `kernel_make.sh` | Log location | `KERNEL_LOG_DIR=<tmp>` | OK, `.std.log` + `.err.log` |
| 2026-10-12 | `gen-initrd.sh` | Dry run on real `/lib/modules` | `6.18.38-gentoo`, `6.18.38-gentoo-dist-bin`, … | Prints commands; `-dist-bin` and plain kernels map to the same name (known limitation) |
| 2026-12-23 | Translations | `make install` into a sandbox, scripts run on a fake tree | `PREFIX=/usr` and default `/usr/local` (TEXTDOMAINDIR rewritten); `LANG=es_ES.UTF-8` and `LANG=C`; `boot_update.sh`, `config.save.sh`, `boot_new.sh` (bad `KERNEL_DIR`), `kernel_make.sh` (fake `make`); no `gettext.sh` in PATH | Spanish / English as expected; fallback prints English; `boot_new.sh` still exits 1 |
| 2026-12-23 | `conf.d` | main file + `10-a.conf` + `20-b.conf`, each setting `BOOT_DIR` | `20-b.conf` wins; without `conf.d` files the main file applies |
| 2026-12-23 | `boot_update.sh` | No kernels in `BOOT_DIR` | empty dir, `LANG=es_ES.UTF-8` and `C` | error message, exit 1, no links created (was: links to `gentoo-*`) |
| 2026-12-23 | `kernel_make.sh` | `@module-rebuild` step (fake `make`, `emerge`, `boot_new.sh`) | default; `KERNEL_MODULE_REBUILD=0`; `emerge` failing | runs after `modules_install`, then `boot_new.sh`, exit 0; skipped, exit 0; stops with exit 5 |

## Not tested yet

- Real `emerge app-admin/sysadmin-tools` as root (ebuild phases need root for ownership).
- Real kernel build / dracut run on hardware.
- Any `bin/common/` script (none yet).
