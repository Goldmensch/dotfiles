{ config, ... }:

{
  services.paperless = {
    enable = true;

    address = "192.168.168.168";
    port = 28981;

    passwordFile = config.age.secrets.paperless-admin-pw.path;
    consumptionDir = "/srv/share/paperless-inbox";

    environmentFile = config.age.secrets."paperless-groq.env".path;

    settings = {
      PAPERLESS_OCR_LANGUAGE = "deu";
      PAPERLESS_TIME_ZONE = "Europe/Berlin";

      PAPERLESS_ADMIN_USER = "nick";
      PAPERLESS_ADMIN_MAIL_FILE = config.age.secrets.paperless-admin-mail.path;

      PAPERLESS_CONSUMER_STABILITY_DELAY = "30";
      PAPERLESS_TRAIN_TASK_CRON = "0 3 * * *";
      PAPERLESS_TASK_WORKERS = "2";
      PAPERLESS_OCR_CLEAN = "none";
      PAPERLESS_THREADS_PER_WORKER = "2";
      PAPERLESS_URL = "http://paperless.homeserver";
      PAPERLESS_ALLOWED_HOSTS = "paperless.homeserver,192.168.168.168,localhost,127.0.0.1";

      PAPERLESS_FILENAME_FORMAT = "{{ created_year }}/{{ correspondent }}/{{ document_type }}/{{ title }}";

      PAPERLESS_AI_ENABLED = true;
      PAPERLESS_AI_LLM_BACKEND = "openai-like";
      PAPERLESS_AI_LLM_ENDPOINT = "https://api.groq.com/openai/v1";
      PAPERLESS_AI_LLM_MODEL = "qwen/qwen3.8-27b";
      PAPERLESS_AI_LLM_OUTPUT_LANGUAGE = "German";
      PAPERLESS_AI_LLM_REQUEST_TIMEOUT = 120;
    };
  };

  users.users.paperless.extraGroups = [ "fileshare" ];

  systemd.tmpfiles.rules = [
    "d /srv/share/paperless-inbox 2770 homie fileshare -"
  ];

  networking.firewall.allowedTCPPorts = [ 28981 ];
}
