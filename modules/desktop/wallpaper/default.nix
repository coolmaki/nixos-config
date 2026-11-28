{ config, lib, pkgs, inputs, ... }:
{
  environment.systemPackages = [
    inputs.awww.packages.${pkgs.stdenv.hostPlatform.system}.awww
    (pkgs.writeShellScriptBin "set-wallpaper" ''
      N="''${1:-1}"
      IMAGE="${config.host.repo}/modules/desktop/wallpaper/wp''${N}.jpg"
      if [ ! -f "$IMAGE" ]; then
        echo "Wallpaper not found: $IMAGE" >&2
        exit 1
      fi
      awww img "$IMAGE" --transition-type fade --transition-duration 0.5
    '')
  ];

  environment.variables.PATH =
    [ "$PATH" "${config.host.repo}/modules/desktop/wallpaper" ];
}
