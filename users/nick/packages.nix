{ pkgs, ... }:
{
  home.packages = with pkgs; [
    efibootmgr
    sbctl

    thunderbird

    parted
    bitwarden-desktop

    discord

    htop
    git
    wget
    karere

    starship

    gparted

    zip
    unzip
    jetbrains.idea
  ];
}
