{ config, lib, pkgs, ... }:
{
  home-manager.users.${config.host.user} = {
    programs.helix = {
      enable = true;
      defaultEditor = true;
      settings.theme = "github_dark";
    };

    programs.neovim = {
      enable = true;
      initLua = ''
        -- Use spaces over tabs
        vim.opt.expandtab = true

        -- A tab is 4 spaces
        vim.opt.tabstop = 4
        vim.opt.shiftwidth = 4
        vim.opt.softtabstop = 4

        -- Match terminal background color
        vim.opt.background = "dark"
        vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
      '';
    };
  };
}
