{ config, lib, pkgs, ... }:

{
  imports = [
    ./modules/whitelist
    ./modules/utils
    ./modules/ai
    ./modules/dev
    ./modules/containers
    ./modules/browser
    ./modules/terminal
    ./modules/files
    ./modules/learning
    ./modules/theme
    ./modules/desktop
  ];

  # ------------------------------------------------------------
  # Options
  # ------------------------------------------------------------

  options.host.user = lib.mkOption {
    type = lib.types.str;
    description = "Primary user that Home Manager configures.";
  };

  options.host.repo = lib.mkOption {
    type = lib.types.str;
    default = "/home/${config.host.user}/nixos-config";
    description = "Path to the nixos-config repository.";
  };

  # ------------------------------------------------------------
  # Config
  # ------------------------------------------------------------

  config = {
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    environment.systemPackages = with pkgs; [ pciutils usbutils ];

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.users.${config.host.user}.home.stateVersion = config.system.stateVersion;
  };
}
