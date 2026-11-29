# Desktop

Graphical environment: window manager (Hyprland), shell (Quickshell), display
manager (SDDM), and all desktop submodules.

`modules/desktop/default.nix` is the glue: SDDM, graphics, polkit, and upower.

| Submodule | Path | Description |
|-----------|------|-------------|
| window-manager | `modules/desktop/window-manager/` | Hyprland compositor (config in `config/`) |
| shell | `modules/desktop/shell/` | Quickshell (config in `config/`), qslock PAM |
| wallpaper | `modules/desktop/wallpaper/` | Wallpapers, awww daemon, `set-wallpaper` script |
| browser | `modules/desktop/browser/` | Web browser (zen-browser) |
| terminal | `modules/desktop/terminal/` | zsh, starship, foot, ghostty |
| files | `modules/desktop/files/` | File manager and preview (yazi) |
| theme | `modules/desktop/theme/` | GTK theming (catppuccin-gtk) |
| editor | `modules/desktop/editor/` | GUI editor (vscode) |
| apps | `modules/desktop/apps/` | General GUI apps (obsidian, projectlibre) |
| audio | `modules/desktop/audio/` | PipeWire with PulseAudio compatibility |
| cursor | `modules/desktop/cursor/` | Cursor theme and XCURSOR variables |
| fonts | `modules/desktop/fonts/` | Nerd fonts |
| clipboard | `modules/desktop/clipboard/` | wl-clipboard, cliphist |
| controls | `modules/desktop/controls/` | Media and brightness controls |
