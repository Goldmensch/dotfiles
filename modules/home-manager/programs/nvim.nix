{ pkgs, ... }: {
  programs.lazyvim = {
    enable = true;
    extras = {
      lang.nix.enable = true;
    };

    extraPackages = with pkgs; [
      nixd
      nixfmt
      statix
    ];
  };

  home.sessionVariables = {
    EDITOR = "${pkgs.neovim}/bin/nvim";
    VISUAL = "${pkgs.neovim}/bin/nvim";
  };
}
