{ config, lib, pkgs, ... }:
{
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;
  hardware.bluetooth.settings.General.FastConnectable = true;
  environment.systemPackages = [ pkgs.bluetui ];
}
