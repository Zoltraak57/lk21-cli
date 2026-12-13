PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
DESTDIR ?=

.PHONY: install uninstall test check

install:
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 755 lk21-cli "$(DESTDIR)$(BINDIR)/lk21-cli"

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/lk21-cli"

test:
	sh tests/run.sh

check:
	sh -n lk21-cli
	sh -n install.sh
	sh -n install.id.sh
	sh tests/run.sh
