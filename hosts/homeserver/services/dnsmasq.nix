{
  services.dnsmasq = {

    enable = true;

    settings = {
      # Nur am Ethernet-Interface lauschen
      interface = "end0";
      bind-interfaces = true;

      # Upstream-DNS: FRITZ!Box
      no-resolv = true;
      server = [ "192.168.168.1" ];

      domain-needed = true;
      bogus-priv = true;
      no-hosts = true;
      # Lokale Domain nicht ins Internet weiterleiten
      local = "/homeserver/";

      # Lokale DNS-Einträge
      address = [
        "/paperless.homeserver/192.168.168.168"
        "/hm.homeserver/192.168.168.168"
        "/homeserver/192.168.168.168"
      ];
    };
  };
}
