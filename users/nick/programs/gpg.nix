{
  programs.gpg = {
    scdaemonSettings.disable-ccid = true;
    enable = true;
    publicKeys = [
      {
        source = ../keys/yubikey.asc;
        trust = 5;
      }
    ];
  };

  services = {
    gpg-agent = {
      enable = true;
      enableSshSupport = true;
      enableScDaemon = true;
    };
  };
}
