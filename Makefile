FOLDER = ~/github ~/.terraform.d/plugin-cache

.PHONY: default
default: softwareupdate stow bundle mise $(FOLDER)

# Tasks

.PHONY: bundle
bundle: | /opt/homebrew/bin/brew
	brew update
	brew bundle
	mas upgrade
	brew cleanup

.PHONY: mise
mise: | stow
	mise upgrade --global

.PHONY: softwareupdate
softwareupdate:
	softwareupdate -ai --verbose

.PHONY: stow
stow: | bundle
	stow --no-folding -t "$(HOME)" -R dotfiles

# Files

$(FOLDER): | stow
	mkdir -p $@

/opt/homebrew/bin/brew:
	/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	eval "$(/opt/homebrew/bin/brew shellenv)"
