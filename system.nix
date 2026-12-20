{ config, lib, pkgs, ... }:

{
  imports = [
    ./modules/whitelist
    ./modules/tools
    ./modules/dev
    ./modules/virtualization
    ./modules/vpn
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

    networking.networkmanager.enable = true;

    time.timeZone = "Australia/Brisbane";
    i18n.defaultLocale = "en_AU.UTF-8";
    console.keyMap = "us";

    users.users.${config.host.user} = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" ];
    };

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.users.${config.host.user}.home.stateVersion = config.system.stateVersion;
  };
}
