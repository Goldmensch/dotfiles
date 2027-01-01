{
  imports = [
    ../../../modules/nixos/bootloader/limine_secure.nix
    ../../../modules/nixos/fingerprint
    ../default.nix
    ./hardware.nix
  ];

  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
  ];

  networking.hostName = "roberto";
  system.stateVersion = "23.06";
}
