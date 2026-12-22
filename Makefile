# SPDX-License-Identifier: GPL-3.0-or-later
PREFIX     ?= /usr/local
SBINDIR    ?= $(PREFIX)/sbin
SYSCONFDIR ?= /etc
LOCALEDIR  ?= $(PREFIX)/share/locale
DESTDIR    ?=

# Gentoo-only scripts (kernel/boot) are installed when GENTOO=1; auto-detected by default.
GENTOO ?= $(if $(wildcard /etc/gentoo-release),1,0)

COMMON_SCRIPTS := $(wildcard bin/common/*.sh)
GENTOO_SCRIPTS := $(wildcard bin/gentoo/*.sh)
SCRIPTS := $(strip $(COMMON_SCRIPTS) $(if $(filter 1,$(GENTOO)),$(GENTOO_SCRIPTS)))

# Translations: every po/*.po, or only those in LINGUAS when it is set
PO_ALL := $(wildcard po/*.po)
PO     := $(if $(LINGUAS),$(filter $(addprefix po/,$(addsuffix .po,$(LINGUAS))),$(PO_ALL)),$(PO_ALL))
MO     := $(PO:.po=.mo)

.PHONY: all po install uninstall check clean

all: $(MO)

%.mo: %.po
	msgfmt -c -o $@ $<

# After changing messages: make po, translate the empty entries, make
po: po/sysadmin-tools.pot
	for f in $(PO_ALL); do msgmerge -q --update --backup=none $$f $<; done

po/sysadmin-tools.pot: $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS)
	xgettext -L Shell -k -kgettext -keval_gettext --from-code=UTF-8 --package-name=sysadmin-tools \
		--copyright-holder='Iván Vicente Escrivá Aparisi' --msgid-bugs-address=https://github.com/iescriva/sysadmin-tools/issues -o $@ $^
	sed -i '1s/.*/# Messages of sysadmin-tools./; 2s/YEAR/2026/; 4s/.*/# Iván Vicente Escrivá Aparisi, 2026./' $@

install: all
	install -d $(DESTDIR)$(SBINDIR)
	@for f in $(SCRIPTS); do \
		sed 's|TEXTDOMAINDIR:-/usr/share/locale|TEXTDOMAINDIR:-$(LOCALEDIR)|' $$f > $(DESTDIR)$(SBINDIR)/$$(basename $$f) && \
		chmod 0755 $(DESTDIR)$(SBINDIR)/$$(basename $$f) || exit 1; \
	done
	@for m in $(MO); do \
		l=$$(basename $$m .mo); install -D -m 0644 $$m $(DESTDIR)$(LOCALEDIR)/$$l/LC_MESSAGES/sysadmin-tools.mo || exit 1; \
	done
	install -d $(DESTDIR)$(SYSCONFDIR)/sysadmin-tools.conf.d
	@if [ ! -e $(DESTDIR)$(SYSCONFDIR)/sysadmin-tools.conf ]; then \
		install -m 0644 etc/sysadmin-tools.conf $(DESTDIR)$(SYSCONFDIR)/sysadmin-tools.conf; \
	else \
		echo "Keeping existing $(SYSCONFDIR)/sysadmin-tools.conf"; \
	fi

uninstall:
	rm -f $(addprefix $(DESTDIR)$(SBINDIR)/,$(notdir $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS)))
	rm -f $(DESTDIR)$(LOCALEDIR)/*/LC_MESSAGES/sysadmin-tools.mo

check:
	@for f in $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS); do bash -n "$$f" || exit 1; done
	@if command -v shellcheck >/dev/null; then shellcheck -S warning $(COMMON_SCRIPTS) $(GENTOO_SCRIPTS); fi
	@echo "check OK"

clean:
	rm -f po/*.mo
