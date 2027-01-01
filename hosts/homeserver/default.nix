{
  imports = [
    ../../modules/nixos/base/flake_lix.nix
    ../../modules/users/homie.nix
    ../../modules/nixos/reboot
    ./storage/disko_ssd.nix
    ./storage/disko_hdd.nix
    ./storage/backup.nix
    ../../modules/nixos/locale/de_DE.nix
    ./services
    ./secrets.nix
  ];

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "no";
  };

  networking = {
    hostName = "homeserver";

    useNetworkd = true;
    firewall.allowedUDPPorts = [
      5353
<<<<<<< HEAD
      53
    ];
    firewall.allowedTCPPorts = [
      53
      80
=======
      # tuya discovery
      6666
      6667
>>>>>>> e6452bc (Things)
    ];
  };

  systemd.network.networks = {
    "99-ethernet-default-dhcp".networkConfig.MulticastDNS = "yes";
  };

  system.stateVersion = "26.06";
}
