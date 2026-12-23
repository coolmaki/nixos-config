{ config, lib, pkgs, inputs, ... }:
let
  awww = inputs.awww.packages.${pkgs.stdenv.hostPlatform.system}.awww;
  setWallpaper = pkgs.writeShellApplication {
    name = "set-wallpaper";
    runtimeInputs = [ awww ];
    text = ''
      WALLPAPER_DIR=${lib.escapeShellArg "${config.host.repo}/modules/desktop/wallpaper"}
    '' + builtins.readFile ../../../scripts/set-wallpaper.sh;
  };
  startWallpaper = pkgs.writeShellApplication {
    name = "start-wallpaper";
    runtimeInputs = [ awww setWallpaper ];
    text = builtins.readFile ../../../scripts/start-wallpaper.sh;
  };
in {
  environment.systemPackages = [
    awww
    setWallpaper
    startWallpaper
  ];

  environment.variables.PATH =
    [ "$PATH" "${config.host.repo}/modules/desktop/wallpaper" ];
}
