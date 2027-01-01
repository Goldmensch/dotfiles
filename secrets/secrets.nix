let
  computhor = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPFde+UWUrcyaOzQjjQ9pFXjYQc1JMnwZUreBxQdacdJ root@computhor";
  yubikey = "age1yubikey1qv3rpfuvt4edlawp3n0j9v2qg0w82qm4ykhcmhwlgm4352sfvdfg65en37d";
  homeserver = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBfpBFRwMNhkLILhP9J8RfOEvY9tutJ6qZydUXEdgPkE root@homeserver";
  roberto = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJbg6VZR91lVCpuJqPMLsUTV1BTIctuDmppCvWglGZzd nick@roberto";

  homeserver-rec = [
    yubikey
    homeserver
  ];
in
{
  "homeserver/mosquitto-hass-pw.yaml.age".publicKeys = homeserver-rec;
  "homeserver/cloudflared-token.age".publicKeys = homeserver-rec;
  "homeserver/samba-pw.age".publicKeys = homeserver-rec ++ [
    computhor
    roberto
  ];
  "homeserver/restic-pw.age".publicKeys = homeserver-rec;
  "homeserver/paperless-admin-pw.age".publicKeys = homeserver-rec;
  "homeserver/paperless-admin-mail.age".publicKeys = homeserver-rec;
  "homeserver/paperless-groq.env.age".publicKeys = homeserver-rec;
}
