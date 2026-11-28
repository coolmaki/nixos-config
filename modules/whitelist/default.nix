{ config, lib, ... }:
{
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "broadcom-sta"              # hardware
      "apple-t2-firmware.tar.gz"  # hardware
      "vscode"                    # desktop/editor
      "obsidian"                  # desktop/apps
    ];

  nixpkgs.config.allowInsecurePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "broadcom-sta"   # hardware
    ];
}
