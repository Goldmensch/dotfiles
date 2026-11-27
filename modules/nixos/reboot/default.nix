{ pkgs, ... }:

{
  systemd.timers.daily-reboot = {
    description = "Daily system reboot";
    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnCalendar = "*-*-* 04:00:00";
      Persistent = true;
    };
  };

  systemd.services.daily-reboot = {
    description = "Daily system reboot";

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.systemd}/bin/reboot";
    };
  };
}
