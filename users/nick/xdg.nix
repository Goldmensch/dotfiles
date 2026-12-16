{ pkgs, lib, ... }:

{
  xdg = {
    mimeApps = {
      enable = true;

      defaultApplications = {
        # Webbrowser
        "text/html" = [ "firefox.desktop" ];
        "application/xhtml+xml" = [ "firefox.desktop" ];
        "x-scheme-handler/http" = [ "firefox.desktop" ];
        "x-scheme-handler/https" = [ "firefox.desktop" ];

        # PDF
        "application/pdf" = [ "firefox.desktop" ];

        # Dateimanager
        "inode/directory" = [ "yazi.desktop" ];

        # E-Mail
        "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
        "message/rfc822" = [ "thunderbird.desktop" ];

        # Kalender
        "text/calendar" = [ "thunderbird.desktop" ];

        # Texteditor
        "text/plain" = [ "neovim.desktop" ];
        "text/markdown" = [ "neovim.desktop" ];
        "text/x-nix" = [ "neovim.desktop" ];
      };
    };

    userDirs = {
      enable = true;
      createDirectories = true;

      desktop = "$HOME/Desktop";
      documents = "$HOME/Documents";
      download = "$HOME/Downloads";
      music = "$HOME/Music";
      pictures = "$HOME/Pictures";
      publicShare = "$HOME/Public";
      templates = "$HOME/Templates";
      videos = "$HOME/Videos";
    };
  };
}
