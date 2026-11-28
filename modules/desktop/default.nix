{ inputs, config, lib, pkgs, ... }:
let
  repo = config.host.repo;
  uiDir = "${repo}/modules/desktop";
in {
  imports = [
    ./window-manager
    ./shell
    ./wallpaper
  ];

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };
  hardware.graphics.enable = true;
  security.polkit.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.upower.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
  ];

  environment.systemPackages = with pkgs; [
    quickshell
    wl-clipboard
    cliphist
    brightnessctl
    playerctl
    capitaine-cursors
    inputs.awww.packages.${pkgs.stdenv.hostPlatform.system}.awww
  ];

  environment.variables = {
    XCURSOR_THEME = "capitaine-cursors";
    XCURSOR_SIZE = "24";
    PATH = [ "$PATH" "/home/${config.host.user}/nixos-config/modules/desktop/wallpaper" ];
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  security.pam.services.qslock = {
    text = ''
      auth required pam_unix.so
    '';
  };

  home-manager.users.${config.host.user} = { config, ... }: {
    xdg.configFile."hypr".source = config.lib.file.mkOutOfStoreSymlink "${uiDir}/window-manager/ui";
    xdg.configFile."quickshell".source = config.lib.file.mkOutOfStoreSymlink "${uiDir}/shell/ui";
  };
}