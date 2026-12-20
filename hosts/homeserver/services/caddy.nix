{
  services.caddy = {
    enable = true;

    virtualHosts = {
      "http://paperless.homeserver".extraConfig = ''
        reverse_proxy 192.168.168.168:28981
      '';

      "http://hm.homeserver".extraConfig = ''
        reverse_proxy 192.168.168.168:8123
      '';
    };
  };
}
