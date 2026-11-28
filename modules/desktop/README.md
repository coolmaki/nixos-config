# Desktop

Graphical environment: window manager (Hyprland), shell (Quickshell), display
manager (SDDM), and wallpaper tooling.

| Submodule | Path | Description |
|-----------|------|-------------|
| desktop (glue) | `modules/desktop/default.nix` | SDDM, graphics, pipewire, fonts, polkit, xdg symlinks |
| window manager | `modules/desktop/window-manager/` | Hyprland (config in `ui/`) |
| shell | `modules/desktop/shell/` | Quickshell (config in `ui/`), qslock pam |
| wallpaper | `modules/desktop/wallpaper/` | wallpapers + `set-wallpaper` script |