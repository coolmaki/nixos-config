{ config, pkgs, inputs, ... }:
let
  awww = inputs.awww.packages.${pkgs.stdenv.hostPlatform.system}.awww;
  setWallpaper = pkgs.writeShellApplication {
    name = "set-wallpaper";
    runtimeInputs = [ awww ];
    runtimeEnv.WALLPAPER_DIR = "${config.host.repo}/modules/desktop/wallpaper";
    text = builtins.readFile ../../../scripts/set-wallpaper.sh;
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
