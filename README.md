# sysadmin-tools

Small shell utilities I use to administer my machines, mostly Gentoo.

| Script | Scope | What it does |
|---|---|---|
| `kernel_make.sh` | Gentoo | Builds `bzImage` + modules in `/usr/src/linux` with half the cores, runs `emerge @module-rebuild`, then `boot_new.sh`. Logs to `<KERNEL_LOG_DIR>/kernel_make.sh.{std,err}.log`. |
| `boot_new.sh` | Gentoo | Copies the new kernel to `/boot/gentoo-<ver>.kernel` (reflink when possible) and builds `gentoo-<ver>.initrd` with dracut. Previous files are kept with a timestamp suffix. |
| `boot_update.sh` | Gentoo | Lists `/boot/gentoo-*.kernel` and points `gnu_linux.{kernel,initrd}` at the newest one. |
| `config.save.sh` | Gentoo | Saves every `/usr/src/linux-*/.config` into `/usr/src/config/`, archiving changed copies with a timestamp. |
| `gen-initrd.sh` | Gentoo | Dry run: prints the dracut command for each kernel in `/lib/modules`. |

## Install

**Gentoo**, from the [iescriva overlay](https://github.com/iescriva/gentoo-overlay):

```sh
eselect repository add iescriva git https://github.com/iescriva/gentoo-overlay.git
emaint sync -r iescriva
emerge app-admin/sysadmin-tools
```

**Any other system**:

```sh
git clone https://github.com/iescriva/sysadmin-tools.git
cd sysadmin-tools
sudo make install            # PREFIX=/usr/local by default, GENTOO=0|1 to force; needs gettext
```

## Translations

Messages use GNU gettext (domain `sysadmin-tools`); English when no translation matches. Available: Spanish (`po/es.po`). After changing a message: `make po`, translate the empty entries, `make`. `LINGUAS="es"` limits what `make install` installs.

## Configuration

Paths can be overridden in `/etc/sysadmin-tools.conf.d/*.conf`, so updates never touch your settings; `/etc/sysadmin-tools.conf` lists every variable with its default. See [docs/configuration.md](docs/configuration.md).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
