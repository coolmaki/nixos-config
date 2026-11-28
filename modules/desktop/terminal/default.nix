{ config, lib, pkgs, ... }:
let
  repo = config.host.repo;
in {
  programs.zsh.enable = true;
  users.users.${config.host.user}.shell = pkgs.zsh;

  home-manager.users.${config.host.user} = { config, pkgs, ... }: {
    home.sessionVariables.SHELL = "${pkgs.zsh}/bin/zsh";
    home.packages = [ pkgs.starship ];

    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      autosuggestion.highlight = "fg=#585b70";
      syntaxHighlighting.enable = true;
      initContent = ''
        eval "$(starship init zsh)"
        if [ -n "$GHOSTTY" ]; then
          source "${pkgs.ghostty}/share/ghostty/shell-integration/zsh/ghostty-integration"
        fi
      '';
    };

    xdg.configFile."starship.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/modules/desktop/terminal/config/starship.toml";
    xdg.configFile."foot/foot.ini".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/modules/desktop/terminal/config/foot.ini";
    xdg.configFile."ghostty/config".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/modules/desktop/terminal/config/ghostty";
  };

  environment.systemPackages = [
    pkgs.foot
    pkgs.ghostty
  ];
}
