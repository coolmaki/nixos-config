{ config, lib, pkgs, ... }:
{
  home-manager.users.${config.host.user} = {
    programs.vscode = {
      enable = true;
      profiles.default.userSettings = {
        "editor.fontFamily" = "'JetBrainsMono Nerd Font', monospace";
        "terminal.integrated.fontFamily" = "'JetBrainsMono Nerd Font', monospace";
        "workbench.sideBar.location" = "right";
      };
    };
  };
}