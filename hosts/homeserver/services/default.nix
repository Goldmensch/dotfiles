{
  imports = [
    ./cloudflared.nix
    ./matter-server.nix
    ./mosquitto.nix
    ./zigbee2mqtt.nix
    ./paperless-ngx.nix
    ./caddy.nix
    ./dnsmasq.nix
    ./samba.nix
    ./home_assistant
  ];
}
