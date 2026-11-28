# NixOS Config

Modular NixOS configuration with Home Manager integration.

## Quick start

```bash
sudo nixos-rebuild switch --flake .#nano
sudo nixos-rebuild switch --flake .#latte
```

## Structure

```
nixos-config/
├── flake.nix                  # Entry point — nixosSystem for each host
├── system.nix                 # Composition root — imports all modules, defines host.*
├── modules/                   # Feature modules (see modules/README.md)
│   ├── ai/                    # AI tools
│   ├── browser/               # Web browser
│   ├── containers/            # Container runtime
│   ├── dev/                   # Development tools
│   ├── files/                 # File manager
│   ├── learning/              # Learning tools
│   ├── terminal/              # Shell + prompt + terminal emulator
│   ├── theme/                 # GTK theming
│   ├── utils/                 # General utils
│   ├── whitelist/             # License whitelisting
│   └── desktop/               # Graphical environment
│       ├── window-manager/    # Hyprland (ui/)
│       ├── shell/             # Quickshell (ui/)
│       └── wallpaper/         # wallpapers + set-wallpaper
├── hosts/                     # Host definitions (one directory per machine)
│   ├── latte/
│   │   ├── default.nix
│   │   ├── hardware.nix
│   │   └── hardware-configuration.nix
│   └── nano/
│       ├── default.nix
│       ├── hardware-configuration.nix
│       └── firmware/brcm/
└── home/
    └── maki/                  # Per-user Home Manager config
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for design decisions and conventions.