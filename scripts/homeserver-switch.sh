#!/bin/sh

nixos-rebuild switch \
  --flake /home/nick/dotfiles#homeserver \
  --accept-flake-config \
  --target-host homie@192.168.168.168 \
  --ask-sudo-password \
  --sudo 
