# dotfiles

## Install

On macOS:

```
git clone git@github.com:waymondo/mondotfiles.git "$HOME/dotfiles"
cd ~/dotfiles
./bin/macos.sh
```

Then log out and back in.

To push to GitHub and sign commits, follow their docs for adding SSH & GPG keys.

## Syncing

This uses [Stow](https://www.gnu.org/software/stow/) to sync dotfiles to the `$HOME` folder. After adding a new file or directory to sync here, run:

```
stow .
```
