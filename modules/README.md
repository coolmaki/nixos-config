# Modules

Feature modules imported by `system.nix` (the composition root). All modules are
enabled unconditionally for every host.

| Module | Path | Description |
|--------|------|-------------|
| desktop | `modules/desktop/` | Graphical environment (Hyprland, Quickshell, SDDM) |
| ai | `modules/ai/` | AI coding tools (opencode) |
| browser | `modules/browser/` | Web browser (zen-browser) |
| containers | `modules/containers/` | Container runtime (podman) |
| dev | `modules/dev/` | Development tools |
| files | `modules/files/` | File manager (yazi) |
| learning | `modules/learning/` | Learning tools (obsidian, projectlibre) |
| terminal | `modules/terminal/` | Shell (zsh), prompt (starship), terminal emulator (foot, ghostty) |
| theme | `modules/theme/` | System theming (GTK) |
| utils | `modules/utils/` | General utils (unzip) |
| whitelist | `modules/whitelist/` | Unfree/insecure package license whitelisting |