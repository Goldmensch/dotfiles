{ pkgs, config, ... }:

let
  backupMount = "/mnt/backup-hdd";
  marker = "/run/restic-backups-hdd/mounted-by-job";

in
{
  environment.systemPackages = [
    pkgs.restic
  ];

  services.restic.backups.hdd = {
    user = "root";

    repository = "${backupMount}/restic";
    passwordFile = config.age.secrets.restic-pw.path;

    initialize = true;

    paths = [
      "/etc"
      "/home"
      "/root"
      "/var/lib"
      "/srv"
    ];

    exclude = [
      "/var/cache"
      "/var/tmp"
      "/home/*/.cache"
      "/root/.cache"

      # Docker-Laufzeitdaten ausschließen.
      # Persistente Volumes bleiben enthalten.
      "/var/lib/docker/overlay2"
      "/var/lib/docker/image"
      "/var/lib/docker/buildkit"
      "/var/lib/docker/containers"
    ];

    # Genau die letzten drei Snapshots behalten.
    pruneOpts = [
      "--keep-last 7"
    ];

    # Jeden Tag um 02:00 Uhr
    timerConfig = {
      OnCalendar = "*-*-* 02:00";
      Persistent = true;
    };

    # HDD vor dem Backup mounten.
    backupPrepareCommand = ''
      set -eu

      if ! ${pkgs.util-linux}/bin/mountpoint -q ${backupMount}; then
        ${pkgs.util-linux}/bin/mount ${backupMount}
        ${pkgs.coreutils}/bin/touch ${marker}
      fi
    '';

    # HDD nach dem Backup wieder aushängen,
    # sofern sie durch diesen Job gemountet wurde.
    backupCleanupCommand = ''
      set -eu

      if [ -e ${marker} ]; then
        if ${pkgs.util-linux}/bin/mountpoint -q ${backupMount}; then
          ${pkgs.util-linux}/bin/umount ${backupMount}
        fi

        ${pkgs.coreutils}/bin/rm -f ${marker}
      fi
    '';
  };
}
