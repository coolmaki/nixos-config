{ config, lib, pkgs, ... }:
{
  imports = [
    ./window-manager
    ./shell
    ./wallpaper
    ./browser
    ./terminal
    ./files
    ./theme
    ./editor
    ./apps
    ./audio
    ./cursor
    ./fonts
    ./bluetooth
    ./clipboard
    ./controls
  ];

  hardware.graphics.enable = true;
  security.polkit.enable = true;

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --background matrix --cmd "
      + lib.escapeShellArg "${config.programs.uwsm.package}/bin/uwsm start -e -D Hyprland hyprland.desktop";
  };

  services.upower.enable = true;
}
