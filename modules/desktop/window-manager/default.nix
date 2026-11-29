{ config, lib, pkgs, ... }:
let
  repo = config.host.repo;
in {
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  home-manager.users.${config.host.user} = { config, ... }: {
    xdg.configFile."hypr".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/modules/desktop/window-manager/config";
  };
}
