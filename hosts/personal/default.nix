{ pkgs, ... }: {
  imports = [
    ../../modules/nixos/base/flake_lix.nix
    ../../modules/nixos/locale/de_DE.nix
    ../../modules/nixos/sound/default.nix
    ../../modules/nixos/yubikey
    ../../modules/users/nick.nix
    ../../modules/nixos/cosmic
    ../../modules/nixos/printing
    ../../modules/nixos/printing/home_hp_printer.nix
    ../../modules/nixos/cosmic/apod.nix
    ../../modules/nixos/networkshare-home
  ];

  age.identityPaths = [
    "/etc/ssh/ssh_host_ed25519_key"
    "/home/nick/.ssh/id_ed25519"
  ];

  services.apodWallpaper = {
    enable = true;
    user = "nick";

    width = 2560;
    height = 1440;
  };

  environment.cosmic.excludePackages = with pkgs; [
    cosmic-term # replaced by kitty
    cosmic-edit # replaced by nvim
    cosmic-files # replaced by yazi
  ];
}
