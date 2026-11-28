{ config, lib, inputs, ... }:
{
  home-manager.users.${config.host.user} = { config, ... }: {
    imports = [ inputs.zen-browser.homeModules.beta ];

    programs.zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;
    };
  };
}
