{ config, ... }:

{
  services.paperless = {
    enable = true;

    address = "192.168.168.168";
    port = 28981;

    passwordFile = config.age.secrets.paperless-admin-pw.path;
    consumptionDir = "/srv/share/paperless-inbox";

    settings = {
      PAPERLESS_OCR_LANGUAGE = "deu+eng";
      PAPERLESS_TIME_ZONE = "Europe/Berlin";

      PAPERLESS_ADMIN_USER = "nick";
      PAPERLESS_ADMIN_MAIL_FILE = config.age.secrets.paperless-admin-mail.path;

      PAPERLESS_TRAIN_TASK_CRON = "0 3 * * *";
      PAPERLESS_TASK_WORKERS = "1";
      PAPERLESS_THREADS_PER_WORKER = "2";
      PAPERLESS_URL = "http://paperless.homeserver";
      PAPERLESS_ALLOWED_HOSTS = "paperless.homeserver,192.168.168.168,localhost,127.0.0.1";
    };
  };

  users.users.paperless.extraGroups = [ "fileshare" ];

  systemd.tmpfiles.rules = [
    "d /srv/share/paperless-inbox 2770 homie fileshare -"
  ];

  networking.firewall.allowedTCPPorts = [ 28981 ];
}
