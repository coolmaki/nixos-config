{ config, lib, pkgs, ... }:
let
  repo = config.host.repo;
  uwsm = "${config.programs.uwsm.package}/bin/uwsm";
  greeter = pkgs.writeShellApplication {
    name = "quickshell-greeter";
    runtimeInputs = [ pkgs.systemd pkgs.cage pkgs.quickshell config.services.greetd.package ];
    text = builtins.readFile ../../../scripts/start-greeter.sh;
  };
in {
  environment.systemPackages = [ pkgs.quickshell ];

  # The greeter runs as a different user, so it cannot read maki's Home
  # Manager symlink. The QML source is copied to the Nix store instead.
  services.greetd.settings.default_session.command = lib.concatStringsSep " " [
    "${pkgs.coreutils}/bin/env"
    "QS_GREETER_USER=${lib.escapeShellArg config.host.user}"
    "QS_GREETER_UWSM=${lib.escapeShellArg uwsm}"
    "QS_GREETER_CONFIG=${lib.escapeShellArg "${./config}/greeter.qml"}"
    "${greeter}/bin/quickshell-greeter"
  ];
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
