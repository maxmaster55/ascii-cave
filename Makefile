# make            builds the shaders into built/, enough to run bin/cave from here
# make install    puts everything into PREFIX (~/.local)
PREFIX ?= $(HOME)/.local
UNITS ?= $(PREFIX)/share/systemd/user
SWAYIDLE ?= $(shell command -v swayidle)
SHARE = $(PREFIX)/share/ascii-cave

built: look.json $(wildcard world/*)
	rm -rf $@
	bash world/build look.json $@

install: built
	@test -n "$(SWAYIDLE)" || { echo "swayidle is missing"; exit 1; }
	rm -rf $(SHARE)
	mkdir -p $(SHARE) $(PREFIX)/bin $(UNITS)
	cp -r shell apps built look.json look.py cursor.py cursor-names.json decode.glsl niri.kdl $(SHARE)/
	install -m755 bin/cave $(PREFIX)/bin/cave
	for unit in systemd/*.service; do \
	  sed -e 's|@bin@|$(PREFIX)/bin|g' -e 's|@swayidle@|$(SWAYIDLE)|' $$unit >$(UNITS)/$$(basename $$unit); \
	done

uninstall:
	rm -rf $(SHARE) $(PREFIX)/bin/cave
	rm -f $(addprefix $(UNITS)/,$(notdir $(wildcard systemd/*.service)))

.PHONY: install uninstall
