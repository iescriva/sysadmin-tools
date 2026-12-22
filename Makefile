# SPDX-License-Identifier: GPL-3.0-or-later
PREFIX     ?= /usr/local
SBINDIR    ?= $(PREFIX)/sbin
SYSCONFDIR ?= /etc
DESTDIR    ?=

# Gentoo-only scripts (kernel/boot) are installed when GENTOO=1; auto-detected by default.
GENTOO ?= $(if $(wildcard /etc/gentoo-release),1,0)

COMMON_SCRIPTS := $(wildcard bin/common/*.sh)
GENTOO_SCRIPTS := $(wildcard bin/gentoo/*.sh)
SCRIPTS := $(strip $(COMMON_SCRIPTS) $(if $(filter 1,$(GENTOO)),$(GENTOO_SCRIPTS)))

.PHONY: all install uninstall check

all:

install:
	install -d $(DESTDIR)$(SBINDIR)
	$(if $(SCRIPTS),install -m 0755 $(SCRIPTS) $(DESTDIR)$(SBINDIR)/)
	install -d $(DESTDIR)$(SYSCONFDIR)
	@if [ ! -e $(DESTDIR)$(SYSCONFDIR)/sysadmin-tools.conf ]; then \
		install -m 0644 etc/sysadmin-tools.conf $(DESTDIR)$(SYSCONFDIR)/sysadmin-tools.conf; \
	else \
		echo "Keeping existing $(SYSCONFDIR)/sysadmin-tools.conf"; \
	fi

uninstall:
	rm -f $(addprefix $(DESTDIR)$(SBINDIR)/,$(notdir $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS)))

check:
	@for f in $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS); do bash -n "$$f" || exit 1; done
	@if command -v shellcheck >/dev/null; then shellcheck -S warning $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS); fi
	@echo "check OK"
