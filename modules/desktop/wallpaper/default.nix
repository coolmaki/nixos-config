{ config, lib, pkgs, inputs, ... }:
let
  awww = inputs.awww.packages.${pkgs.stdenv.hostPlatform.system}.awww;
in {
  environment.systemPackages = [
    awww
    (pkgs.writeShellScriptBin "set-wallpaper" ''
      N="''${1:-1}"
      IMAGE="${config.host.repo}/modules/desktop/wallpaper/wp''${N}.jpg"
      if [ ! -f "$IMAGE" ]; then
        echo "Wallpaper not found: $IMAGE" >&2
        exit 1
      fi
      awww img "$IMAGE" --transition-type fade --transition-duration 0.5
    '')
    (pkgs.writeShellScriptBin "start-desktop-wallpaper" ''
      # Start the daemon once, then wait for it to advertise an output rather
      # than hoping a fixed sleep will be long enough.
      if ! ${awww}/bin/awww query >/dev/null 2>&1; then
        ${awww}/bin/awww-daemon >/dev/null 2>&1 &
      fi
      ready=0
      for i in $(seq 1 100); do
        if [ -n "$(${awww}/bin/awww query 2>/dev/null)" ]; then
          ready=1
          break
        fi
        sleep 0.1
      done
      if [ "$ready" -ne 1 ]; then
        echo "Wallpaper daemon did not become ready" >&2
        exit 1
      fi
      # A first-login wallpaper should be fully drawn before the cover fades.
      ${awww}/bin/awww img "${config.host.repo}/modules/desktop/wallpaper/wp1.jpg" --transition-type none
    '')
  ];

  environment.variables.PATH =
    [ "$PATH" "${config.host.repo}/modules/desktop/wallpaper" ];
}
