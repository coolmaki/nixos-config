{ config, lib, pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "kbd-backlight" ''
      exec ${pkgs.brightnessctl}/bin/brightnessctl -d ':white:kbd_backlight' "$@"
    '')
  ];

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="leds", KERNEL==":white:kbd_backlight", MODE="0664", GROUP="video"
  '';
}
