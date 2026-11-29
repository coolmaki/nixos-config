{ config, lib, pkgs, ... }:
let
  repo = config.host.repo;
in {
  environment.systemPackages = [ pkgs.quickshell ];

  security.pam.services.qslock = {
    text = ''
      auth required pam_unix.so
    '';
  };

  home-manager.users.${config.host.user} = { config, ... }: {
    xdg.configFile."quickshell".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/modules/desktop/shell/config";
  };
}
