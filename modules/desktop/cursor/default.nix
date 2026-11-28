{ config, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    capitaine-cursors
  ];

  environment.variables = {
    XCURSOR_THEME = "capitaine-cursors";
    XCURSOR_SIZE = "24";
  };
}
