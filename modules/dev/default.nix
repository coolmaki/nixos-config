{ config, lib, pkgs, ... }:
{
  imports = [
    ./c
    ./dotnet
    ./editor
    ./markdown
    ./nodejs
    ./qml
    ./zig
  ];

  environment.systemPackages = with pkgs; [
    git
    gh
    opencode
    lldb
  ];

  home-manager.users.${config.host.user} = {
    programs.git = {
      enable = true;
      package = null; # Git is already installed system-wide.
      settings.core.pager = "delta";
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true;
        side-by-side = true;
        line-numbers = true;
      };
    };
  };
}
