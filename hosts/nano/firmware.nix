{ pkgs, ... }:
{
  hardware.firmware = [
    (pkgs.stdenvNoCC.mkDerivation {
      name = "apple-t2-firmware";
      src = pkgs.requireFile {
        name = "apple-t2-firmware.tar.gz";
        hash = "sha256-d78nbGcWhazgzBmCqua+rM1Fwj1RljHPfTBPEQQTrzM=";
        message = ''
          Apple firmware isn't redistributable. Extract it from your own macOS
          install, then run:
            nix-store --add-fixed sha256 apple-t2-firmware.tar.gz
        '';
      };
      installPhase = ''
        mkdir -p $out/lib/firmware
        tar -xzf $src -C $out/lib/firmware
      '';
    })
  ];
}