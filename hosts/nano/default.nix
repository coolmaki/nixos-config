{ config, lib, nixos-hardware, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./kbd-backlight.nix
  ];

  boot.loader = {
    efi.efiSysMountPoint = "/boot";
    systemd-boot.enable = true;
  };

  system.stateVersion = "26.11";
}
