{ config, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    easyeffects
  ];

  services.pipewire = {
    enable = true;
    pulse.enable = true;

    wireplumber.extraConfig."bluetooth-buffer" = {
      "monitor.bluez.rules" = [
        {
          matches = [
            { "device.name" = "~bluez_card.*"; }
          ];
          actions = {
            update-props = {
              "node.latency" = "512/48000";
              "session.suspend-timeout-seconds" = 0;
            };
          };
        }
      ];
    };
  };
}
