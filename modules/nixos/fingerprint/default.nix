{ pkgs, ... }: {
  services.fprintd = {
    enable = true;

    tod = {
      enable = true;
      driver = pkgs.libfprint-2-tod1-goodix-550a;
    };
  };

  security.pam.services = {
    login.fprintAuth = true;
    cosmic-greeter.fprintAuth = true;
    cosmic-lockscreen.fprintAuth = true;
    sudo.fprintAuth = true;
  };
}
