{ config, lib, pkgs, ... }:
{
  home-manager.users.${config.host.user} = {
    gtk = {
      enable = true;
      theme = {
        name = "Catppuccin-Mocha-Mauve";
        package = pkgs.catppuccin-gtk;
      };
    };
  };
}
