{ config, pkgs, ... }:
{
  users.groups.fileshare = { };

  users.users.homie.extraGroups = [
    "fileshare"
  ];

  # Freigabeverzeichnis mit passenden Rechten erstellen
  systemd.tmpfiles.rules = [
    "d /srv/share 2770 homie fileshare -"
    "d /srv/share/scans 2770 homie fileshare -"
  ];

  services.samba = {
    enable = true;
    openFirewall = true;

    # Kein veraltetes NetBIOS-Browsing oder Winbind notwendig.
    nmbd.enable = false;
    winbindd.enable = false;

    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "homeserver";
        "netbios name" = "HOMESERVER";
        security = "user";
        "server min protocol" = "SMB2_02";
        "map to guest" = "never";
      };

      daten = {
        path = "/srv/share";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";

        "valid users" = [ "homie" ];
        "force group" = "fileshare";

        "create mask" = "0660";
        "directory mask" = "0770";
      };
    };
  };

  system.activationScripts.samba-password = {
    deps = [ "agenix" ];

    text = ''
      set -eu

      password="$(${pkgs.gnused}/bin/sed \
        -n 's/^password=//p' \
        ${config.age.secrets.samba-pw.path})"

      test -n "$password"

      ${pkgs.coreutils}/bin/printf '%s\n%s\n' \
        "$password" "$password" \
        | ${pkgs.samba}/bin/smbpasswd -s -a homie
    '';
  };
}
