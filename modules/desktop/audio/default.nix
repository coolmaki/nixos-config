{ config, lib, ... }:
{
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
}
