{ config, pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.cifs-utils
  ];

  age.secrets.samba-credentials = {
    file = ../../../secrets/homeserver/samba-pw.age;
    mode = "0400";
  };

  fileSystems."/mnt/homeserver" = {
    device = "//192.168.168.168/daten";
    fsType = "cifs";

    options = [
      "credentials=${config.age.secrets.samba-credentials.path}"

      "vers=3.1.1"

      # Lokale Benutzerrechte
      "uid=1000"
      "gid=100"
      "file_mode=0660"
      "dir_mode=0770"

      # Automount
      "_netdev"
      "nofail"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=300"
      "x-systemd.device-timeout=5s"
      "x-systemd.mount-timeout=5s"
    ];
  };
}
