# NixOS Config

Modular NixOS configuration with Home Manager integration.

> AI agent working on this repo? Start with **[AGENTS.md](AGENTS.md)**.

## Quick start

```bash
sudo nixos-rebuild switch --flake .#latte
sudo nixos-rebuild switch --flake .#nano
```

## Structure

```
nixos-config/
├── flake.nix                  # Entry point — flake inputs + nixosConfigurations per host
├── flake.lock                 # Pinned flake inputs
├── system.nix                 # Composition root — imports all modules, defines host.* options
├── modules/                   # Feature modules (always active, unconditionally imported)
│   ├── desktop/               # Graphical environment (Hyprland, Quickshell, SDDM, …)
│   │   ├── default.nix        # Glue: SDDM, graphics, polkit, upower
│   │   ├── window-manager/    # Hyprland compositor
│   │   ├── shell/             # Quickshell + qslock PAM
│   │   ├── wallpaper/         # Wallpapers, awww daemon, set-wallpaper script
│   │   ├── browser/           # Web browser (zen-browser)
│   │   ├── terminal/          # zsh, starship, foot, ghostty
│   │   ├── files/             # File manager (yazi)
│   │   ├── theme/             # GTK theming (catppuccin-gtk)
│   │   ├── editor/            # GUI editor (vscode)
│   │   ├── apps/              # GUI apps (obsidian, projectlibre)
│   │   ├── audio/             # PipeWire
│   │   ├── cursor/            # Cursor theme
│   │   ├── fonts/             # Font packages
│   │   ├── clipboard/         # Clipboard management
│   │   ├── bluetooth/         # Bluetooth
│   │   └── controls/          # Media + brightness
│   ├── dev/                   # Development tools
│   │   ├── default.nix        # git, neovim, gh, opencode
│   │   ├── c/                 # GCC
│   │   ├── dotnet/            # .NET SDK
│   │   ├── editor/            # Additional editor tooling
│   │   ├── markdown/          # Markdown tools
│   │   ├── nodejs/            # Node.js runtime
│   │   └── zig/               # Zig toolchain
│   ├── tools/                 # CLI tools (ripgrep, fd, fastfetch, unzip)
│   ├── vpn/                   # On-demand Proton WireGuard tunnel (sops-nix key)
│   ├── virtualization/        # Containers + VMs
│   │   ├── containers/        # Podman
│   │   └── vm/                # Windows 11 VM (dockur/windows via podman+KVM)
│   └── whitelist/             # Unfree/insecure package license whitelisting
└── hosts/                     # Per-machine definitions
    ├── latte/
    │   ├── default.nix
    │   ├── hardware.nix
    │   └── hardware-configuration.nix
    └── nano/                  # Apple T2 MacBook Pro
        ├── default.nix
        ├── firmware.nix
        ├── hardware-configuration.nix
        └── kbd-backlight.nix
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for design decisions and conventions.
Future improvements are tracked in [IDEAS.md](IDEAS.md).
Upstream fixes to pick up are tracked in [UPSTREAM_FIXES.md](UPSTREAM_FIXES.md).
