{ config, lib, pkgs, ... }:
let
  repo = config.host.repo;
in {
  # Temporary fix for the libinput 1.33.0 palm/hover trackpad crash.
  # Remove when nixos-unstable includes 1.33.1 (see UPSTREAM_FIXES.md).
  nixpkgs.overlays = [
    (_: prev: {
      libinput = prev.libinput.overrideAttrs (_: {
        version = "1.33.1";
        src = prev.fetchFromGitLab {
          domain = "gitlab.freedesktop.org";
          owner = "libinput";
          repo = "libinput";
          tag = "1.33.1";
          hash = "sha256-LwAxnx+/nnWavsEXnmYxHkxHukm/wvupmS5enK2ShaA=";
        };
      });
    })
  ];

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  home-manager.users.${config.host.user} = { config, ... }: {
    xdg.configFile."hypr".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/modules/desktop/window-manager/config";
  };
}
