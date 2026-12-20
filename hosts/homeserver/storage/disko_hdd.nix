{
  disko.devices.disk.backup = {
    type = "disk";

    # UNBEDINGT durch die by-id-Kennung deiner HDD ersetzen!
    device = "/dev/disk/by-id/wwn-0x50014ee2646f6ff9";

    content = {
      type = "gpt";

      partitions.backup = {
        name = "BACKUP";
        type = "8300";
        size = "100%";

        content = {
          type = "btrfs";

          extraArgs = [
            "-f"
            "-L"
            "BACKUP"
          ];

          subvolumes = {
            "/backups" = {
              mountpoint = "/mnt/backup-hdd";

              mountOptions = [
                "noatime"
                "noauto"
                "nofail"
                "x-systemd.device-timeout=10s"
              ];
            };
          };
        };
      };
    };
  };
}
