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

  # Console-only greeter for the first stage of the SDDM -> greetd migration.
  # Keep the proven Hyprland/UWSM session command; no graphical greeter yet.
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command =
      "${config.services.greetd.package}/bin/agreety --cmd '${config.programs.uwsm.package}/bin/uwsm start -e -D Hyprland hyprland.desktop'";
  };

  services.upower.enable = true;
}
