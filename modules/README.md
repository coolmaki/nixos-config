# Modules

Feature modules imported by `system.nix` (the composition root). All modules are
enabled unconditionally for every host.

## Top-level modules

| Module | Path | Description |
|--------|------|-------------|
| desktop | `modules/desktop/` | Graphical environment and all desktop submodules |
| tools | `modules/tools/` | General-purpose CLI tools (unzip, fastfetch, ripgrep, fd) |
| dev | `modules/dev/` | Development tools (git, neovim, gh, opencode) and tech-stack toolchains |
| virtualization | `modules/virtualization/` | Container runtime (podman) and Windows 11 VM |
| whitelist | `modules/whitelist/` | Unfree/insecure package license whitelisting |

## Virtualization submodules

| Module | Path | Description |
|--------|------|-------------|
| containers | `modules/virtualization/containers/` | Container runtime (podman) |
| vm | `modules/virtualization/vm/` | Windows 11 VM (dockur/windows via podman) |

## Desktop submodules

| Module | Path | Description |
|--------|------|-------------|
| window-manager | `modules/desktop/window-manager/` | Hyprland compositor |
| shell | `modules/desktop/shell/` | Quickshell desktop shell and lock screen (qslock) |
| wallpaper | `modules/desktop/wallpaper/` | Wallpapers, awww daemon, set-wallpaper script |
| browser | `modules/desktop/browser/` | Web browser (zen-browser) |
| terminal | `modules/desktop/terminal/` | Shell (zsh), prompt (starship), terminal emulators (foot, ghostty) |
| files | `modules/desktop/files/` | File manager and preview tools (yazi) |
| theme | `modules/desktop/theme/` | System theming (catppuccin-gtk) |
| editor | `modules/desktop/editor/` | GUI editor (vscode) |
| apps | `modules/desktop/apps/` | General-purpose GUI applications (obsidian, projectlibre) |
| audio | `modules/desktop/audio/` | Sound server (pipewire) |
| cursor | `modules/desktop/cursor/` | Cursor theme and XCURSOR variables |
| fonts | `modules/desktop/fonts/` | Font packages (nerd-fonts) |
| clipboard | `modules/desktop/clipboard/` | Clipboard management (wl-clipboard, cliphist) |
| controls | `modules/desktop/controls/` | Media and brightness controls |
