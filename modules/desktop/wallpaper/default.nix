{ config, lib, pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "set-wallpaper" ''
      # Resolve wallpapers from the live repo checkout (consistent with the
      # hypr/quickshell out-of-store symlinks in ../default.nix).
      N="''${1:-1}"
      IMAGE="${config.host.repo}/modules/desktop/wallpaper/wp''${N}.jpg"
      if [ ! -f "$IMAGE" ]; then
        echo "Wallpaper not found: $IMAGE" >&2
        exit 1
      fi
      awww img "$IMAGE" --transition-type fade --transition-duration 0.5
    '')
  ];
}