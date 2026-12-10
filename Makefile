# Every variable can be overridden on the command line, for example:
#   make install DEST=/tmp/test
#
# Works with both FreeBSD make (bmake) and gmake.

# Settings

DEST ?= $(HOME)

# <file in this repo>:<where it goes, relative to DEST>
FILES = \
	zshrc:.zshrc \
	tmux.conf:.tmux.conf \
	xinitrc:.xinitrc \
	config/starship.toml:.config/starship.toml \
	config/btop/themes/monochrome.theme:.config/btop/themes/monochrome.theme \
	config/dunst/dunstrc:.config/dunst/dunstrc \
	config/mpd/mpd.conf:.config/mpd/mpd.conf \
	config/ncmpcpp/config:.config/ncmpcpp/config

.DEFAULT_GOAL := help

##@ General

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*## "} \
		/^##@/ {printf "\n%s\n", substr($$0, 5)} \
		/^[a-z0-9-]+:.*## / {printf "  make %-20s %s\n", $$1, $$2}' Makefile

##@ Configs

.PHONY: install
install: ## Copy every config to its place, overwriting what's there
	@for f in $(FILES); do \
		src=$${f%%:*}; dst=$(DEST)/$${f#*:}; \
		mkdir -p "$${dst%/*}" && cp "$$src" "$$dst" && echo "$$src -> $$dst" || exit 1; \
	done
	@mkdir -p $(DEST)/.config/mpd/playlists   # mpd.conf's playlist_directory

.PHONY: diff
diff: ## Show what install would change (- installed, + repo)
	@for f in $(FILES); do \
		src=$${f%%:*}; dst=$(DEST)/$${f#*:}; \
		diff -u "$$dst" "$$src" 2>/dev/null || [ -e "$$dst" ] || echo "new: $$dst"; \
	done
