# Overview

Hi everyone, welcome to my collection of dotfiles. The dotfiles is geared towards neovim/tmux/MacOS and my job, which is compiler development.

Before blindly initializing and running the commands in this dotfile, do your due diligence first and read through every link here if you're not familiar with one. You can also dive into the configuration files themselves.

Or just installed them and see what works for you :)

https://badumbatish.github.io/posts/jasmine_in_llvm_land_and_config

# For onboarding

Hello future readers, when you rebuild your computer or redo your nixos, follow these steps (read the end of section first if you're not Jasmine):

Run this to enter new shell:

```sh
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#openssh nixpkgs#git nixpkgs#chezmoi nixpkgs#jq
```


After this, take your Blue (yubi)key or Black (yubi)key, plug it in, and run:

```sh
mkdir -p ~/.ssh && chmod 700 ~/.ssh && cd ~/.ssh && ssh-keygen -K   # writes id_ed25519_sk_rk{,.pub}
```


Run:

```
GIT_SSH_COMMAND='ssh -i ~/.ssh/id_ed25519_sk_rk' chezmoi init --apply \
  ssh://git@codeberg.org/badumbatish/dotfiles.git
```

After that, run:

```
~/.local/bin/hms
```


You're done now, now please make your new ssh key on this machine so you don't have to constantly verify your Blue/Black key.

For other users, you can ignore the ssh-keygen step and use the https link
instead. Skip the externals: ~/.config/nix comes from a private repo you can't
clone:

```sh
chezmoi init --apply --exclude=externals https://codeberg.org/badumbatish/dotfiles.git
```
