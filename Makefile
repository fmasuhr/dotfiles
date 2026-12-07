ZSH ?= $(HOME)/.oh-my-zsh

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

.PHONY: ohmyzsh
ohmyzsh: | $(ZSH) $(ZSH)/custom/themes/af-magic.zsh-theme
	sh $(ZSH)/tools/upgrade.sh

.PHONY: softwareupdate
softwareupdate:
	softwareupdate -ai --verbose

.PHONY: stow
stow: | bundle ohmyzsh ~/.ssh
	stow --no-folding -t "$(HOME)" -R dotfiles

# Files

$(FOLDER): | stow
	mkdir -p $@

# Created before stow with the mode ssh-keygen uses, since it holds private keys
# (stow would create it with the default mode 755).
~/.ssh:
	mkdir -m 700 $@

$(ZSH)/custom/themes/af-magic.zsh-theme:
	ln -sf "$(DOTFILES)/themes/$$(basename "$@")" "$@"

$(ZSH):
	sh -c "$$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

/opt/homebrew/bin/brew:
	/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	eval "$(/opt/homebrew/bin/brew shellenv)"
