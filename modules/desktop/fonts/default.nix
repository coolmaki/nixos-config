{ config, lib, pkgs, inputs, ... }:
{
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    inputs.apple-fonts.packages.${pkgs.system}.sf-pro-nerd
    inputs.apple-fonts.packages.${pkgs.system}.sf-mono-nerd
  ];

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "SFProDisplay Nerd Font" ];
    monospace = [ "SFMono Nerd Font" ];
  };
}