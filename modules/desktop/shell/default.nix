{ config, lib, pkgs, ... }:
let
  repo = config.host.repo;
in {
  environment.systemPackages = [ pkgs.quickshell ];

  # The greeter runs as an unprivileged user, before maki's home exists as a
  # login session. Its QML must therefore be in the system closure, not in
  # the out-of-store symlink used for the desktop shell.
  services.greetd = {
    enable = true;
    settings.default_session = {
      user = "greeter";
      command = "${pkgs.cage}/bin/cage -s -- ${pkgs.quickshell}/bin/qs -p ${./config}/Greeter/shell.qml";
    };
  };

  # Quickshell needs a writable cache/state directory even for the greeter.
  users.users.greeter = {
    home = "/var/lib/greetd";
    createHome = true;
  };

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
