{ pkgs, ... }:

{
  # LibreOffice
  programs.libreoffice = {
    enable = true;
    package = pkgs.libreoffice;
  };

  # Rechtschreibprüfung, Silbentrennung und Sprachunterstützung
  home.packages = with pkgs; [
    # Hunspell – Rechtschreibprüfung
    hunspell
    hunspellDicts.de-de
    hunspellDicts.en-us-large
    hunspellDicts.en-gb-large

    # Silbentrennung
    hyphenDicts.de_DE
    hyphenDicts.en_GB

    # Office-kompatible Schriftarten
    # Carlito = metrisch kompatibel mit Calibri
    # Caladea = metrisch kompatibel mit Cambria
    # Liberation = metrisch kompatibel mit Arial, Times New Roman etc.
    caladea
    carlito
    liberation_ttf

    # Allgemeine Unicode-Unterstützung
    dejavu_fonts
    noto-fonts
    noto-fonts-color-emoji
    gyre-fonts
  ];

  # Schriftarten für Home Manager aktivieren
  fonts.fontconfig = {
    enable = true;

    defaultFonts = {
      sansSerif = [
        "Carlito"
        "Liberation Sans"
        "DejaVu Sans"
      ];

      serif = [
        "Caladea"
        "Liberation Serif"
        "DejaVu Serif"
      ];

      monospace = [
        "Liberation Mono"
        "DejaVu Sans Mono"
      ];

      emoji = [
        "Noto Color Emoji"
      ];
    };
  };
}
