{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  user = config.host.user;
  statusFile = "/run/vpn-status";

  statusScript = pkgs.writeShellScript "vpn-status-writer" ''
    echo "$1" > ${statusFile}
    chown ${user}:users ${statusFile} 2>/dev/null || true
  '';

in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  # Path to the age key (generated in manual setup on each host)
  sops.age.keyFile = "/home/${user}/.config/sops/age/keys.txt";

  # ------------------------------------------------------------
  # Secrets — WireGuard private key encrypted with sops
  # ------------------------------------------------------------

  sops.secrets."protonvpn-private-key" = {
    sopsFile = ../../secrets/protonvpn.yaml;
    owner = "root";
    group = "root";
  };

  # ------------------------------------------------------------
  # WireGuard interface: wg-quick handles full-tunnel policy routing and has
  # an explicit autostart option. Do not enable it at boot.
  # ------------------------------------------------------------

  networking.wg-quick.interfaces.proton = {
    autostart = false;
    privateKeyFile = config.sops.secrets."protonvpn-private-key".path;

    address = [ "10.2.0.2/32" ];

    peers = [
      {
        publicKey = "N4vu5ZFsvf3nbKAYnwwXvqeDwxrYOXZKbTSdknB9a1w=";

        allowedIPs = [ "0.0.0.0/0" ];

        endpoint = "185.159.158.191:51820";

        persistentKeepalive = 25;
      }
    ];
  };

  # ------------------------------------------------------------
  # Start only on demand. Do not delay a manual start on NetworkManager's
  # network-online check, which may time out on this machine.
  # ------------------------------------------------------------

  systemd.services.wg-quick-proton = {
    requires = lib.mkForce [ ];
    after = lib.mkForce [ "network.target" ];

    serviceConfig = {
      ExecStartPost = "${statusScript} active";
      ExecStopPost = "${statusScript} inactive";
    };
  };

  # ------------------------------------------------------------
  # Status file — created at boot with correct permissions
  # ------------------------------------------------------------

  systemd.tmpfiles.rules = [
    "f ${statusFile} 0644 ${user} users - inactive"
  ];

  # ------------------------------------------------------------
  # Polkit — allow wheel users to toggle VPN without password
  # ------------------------------------------------------------

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "wg-quick-proton.service" &&
          subject.isInGroup("wheel")) {
        return polkit.Result.YES;
      }
    });
  '';
}
