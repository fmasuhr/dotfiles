# dotfiles

These are my config files to set a working environment

## Getting Started

### Prerequisites

* Mac with Apple silicon running a [supported macOS version](https://support.apple.com/en-us/HT201260)
* Command Line Tools for Xcode: `xcode-select --install`, [download](https://developer.apple.com/download/all/)
  or use [Xcode](https://apps.apple.com/app/xcode/id497799835)

### Installation

Clone the GitHub repository somewhere on your machine (I prefer `~/.dotfiles`)

```sh
git clone https://github.com/fmasuhr/dotfiles.git ~/.dotfiles
```

Configure email as this is done per repository. The git config lives in `~/.config/git/config` and includes `~/.config/git/config.local` for local settings.

```sh
# ~/.config/git/config.local
[user]
  email = your@email.com

[includeIf "hasconfig:remote.*.url:git@github.com:fmasuhr/**"]
  path = ~/.gitconfig.fmasuhr
[includeIf "hasconfig:remote.*.url:https://github.com/fmasuhr/**"]
  path = ~/.gitconfig.fmasuhr
```

For the initial setup, run the `dotfiles` executable once inside the cloned repository to set up the complete environment

```sh
cd ~/.dotfiles
./bin/dotfiles
```

### SSH and commit signing with 1Password

SSH uses the keys stored in [1Password](https://developer.1password.com/docs/ssh/) (`~/.ssh/config` points `IdentityAgent` at its agent), and git signs every commit and tag with an SSH key from 1Password. After the first run of `dotfiles` (which installs 1Password), set this up once per machine:

1. In 1Password, open *Settings* → *Developer* and turn on *Use the SSH agent*.
2. Create or import an SSH key in 1Password and add its public key to GitHub twice under [*SSH and GPG keys*](https://github.com/settings/keys): once as an *Authentication key* and once as a *Signing key*.
3. Configure the public key for signing:

   ```sh
   # ~/.config/git/config.local
   [user]
     signingkey = ssh-ed25519 AAAA...
   ```

   If you use a different key per owner, set `user.signingkey` in that owner's file (e.g. `~/.gitconfig.fmasuhr`) instead.

Until a signing key is configured, every `git commit` fails with `either user.signingkey or gpg.ssh.defaultKeyCommand needs to be configured`. To not sign on a machine, turn it off locally:

```sh
# ~/.config/git/config.local
[commit]
  gpgsign = false
[tag]
  gpgsign = false
```

To verify signatures locally (`git log --show-signature`), list the trusted keys in `~/.ssh/allowed_signers`, one `email key` per line:

```sh
echo "your@email.com ssh-ed25519 AAAA..." >> ~/.ssh/allowed_signers
```

Machine-specific SSH hosts go into `~/.ssh/config.local`, which is included before the defaults and wins over them. On a machine that already has its own `~/.ssh/config`, move it there before running `dotfiles` (stow refuses to replace an existing file):

```sh
mv ~/.ssh/config ~/.ssh/config.local
```

## Features

After the first initialization the `dotfiles` command is on your `PATH` and updates the complete environment (run it regularly, e.g. daily)

```sh
dotfiles
```

If necessary you can also install Homebrew packages only

```sh
dotfiles bundle
```

Or trigger an update of dotfiles via [stow](https://www.gnu.org/software/stow/)

```sh
dotfiles stow
```

Config files live in their [XDG](https://specifications.freedesktop.org/basedir-spec/latest/) location `~/.config/<tool>/` where the tool supports it natively (git, mise, RubyGems), so the home folder stays clean.

### Node.js and Ruby

Node.js and Ruby are installed with [mise](https://mise.jdx.dev). Their global default versions are pinned in [`dotfiles/.config/mise/config.toml`](dotfiles/.config/mise/config.toml) and installed by `dotfiles` (or `dotfiles mise`). Node.js is pinned to its LTS major (`26`) and Ruby to its release series (`4.0`), so `dotfiles` upgrades them to the newest patch release and removes the old one a day later. Global npm packages are installed per Node.js version, so they don't survive a Node.js upgrade: add CLI tools you need everywhere to `~/.config/mise/config.local.toml` instead (e.g. `"npm:typescript" = "latest"`). Ruby is installed from mise's precompiled builds where one exists, and compiled with ruby-build otherwise.

Inside a project, mise switches to the version the project asks for in `mise.toml`, `.nvmrc`, `.node-version` or `.ruby-version` when you `cd` into it. Install a missing version with

```sh
mise install
```

### Projects

The `bin/projects` script helps to sync my starred GitHub repositories into a local folder and keeps them up to date. It will clone repositories that do not exist locally and pull changes for anything that already exists.

```sh
bin/projects
```

By default it syncs all starred repositories in `~/github`. If you want to sync only a specific starred list you can configure a list name and the script will use that list instead.

```sh
# ~/.zshrc.local
export PROJECTS_PATH=~/github
export STARRED_LIST_NAME="my-projects"
```

If `STARRED_LIST_NAME` is empty, the script falls back to syncing every starred repository. If it is set, only repositories that are part of that list are synced.

## Customization

Make your own customizations locally in the following files. Each sits next to the file it extends and is loaded if it exists.

* `~/.aliases.local`
* `~/.config/git/config.local`
* `~/.config/mise/config.local.toml`
* `~/.functions.local`
* `~/.ssh/config.local`
* `~/.zshrc.local`

Executables in the directory `~/.bin.local` are on the `PATH`, before the ones in `bin/`.

## Credits

* Mathias Bynens' [dotfiles](https://github.com/mathiasbynens/dotfiles), where some of the aliases come from
* <https://github.com/joeyhoer/starter>
