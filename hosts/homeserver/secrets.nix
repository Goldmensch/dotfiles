let
  base = ../../secrets/homeserver;
  r-mode = "0400";
in
{
  age.secrets = {
    "mosquitto-hass-pw.yaml" = {
      file = base + "/mosquitto-hass-pw.yaml.age";
      owner = "zigbee2mqtt";
      mode = r-mode;
    };

    cloudflared-token = {
      file = base + "/cloudflared-token.age";
      owner = "cloudflared";
      mode = r-mode;
    };

    restic-pw = {
      file = base + "/restic-pw.age";
      owner = "root";
      mode = r-mode;
    };

    samba-pw = {
      file = base + "/samba-pw.age";
      owner = "homie";
      mode = r-mode;
    };

    paperless-admin-pw = {
      file = base + "/paperless-admin-pw.age";
      owner = "paperless";
      mode = r-mode;
    };

    paperless-admin-mail = {
      file = base + "/paperless-admin-mail.age";
      owner = "paperless";
      mode = r-mode;
    };

    "paperless-groq.env" = {
      file = base + "/paperless-groq.env.age";
      owner = "paperless";
      mode = r-mode;
    };
  };
}
