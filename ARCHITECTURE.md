# Architecture

## Design

### Option namespace

Repo-local options live under `host.*`:

| Option | Defined in | Description |
|--------|-----------|-------------|
| `host.user` | `system.nix` | Primary user that Home Manager configures |
| `host.repo` | `system.nix` | Path to the nixos-config repository (defaults to `/home/<user>/nixos-config`) |

`host.repo` is used to create out-of-store symlinks from the live repo checkout
into the Home Manager home (hypr, quickshell, terminal config, etc.).

### Composition root

`system.nix` is the single composition root. Every host imports it, and it
unconditionally imports every feature module. There is no per-module enable
flag and no graphical-environment gate — all modules are always active.

### Module conventions

- Each feature module lives in `modules/<name>/default.nix`.
- Modules are plain NixOS modules; they set `environment.systemPackages`,
  `services.*`, `programs.*`, and `home-manager.users.${config.host.user}.*`.
- Hardware-specific config lives in `hosts/<hostname>/` (imported by that
  host's `default.nix`).
- Host configs set `host.*` values (via the option defined in `system.nix`).
- Unfree/insecure packages are whitelisted in `modules/whitelist/default.nix`.

### Desktop module

The graphical environment is the `desktop` module, split into submodules:

- `window-manager/` — Hyprland (config under its `ui/`).
- `shell/` — Quickshell (config under its `ui/`) and the `qslock` pam service.
- `wallpaper/` — wallpapers and the `set-wallpaper` script.

`modules/desktop/default.nix` is the glue: SDDM, graphics, pipewire, fonts,
polkit, and the Home Manager xdg symlinks for hypr/quickshell.

### Data flow

```
flake.nix
  └─ nixosSystem <host>   (specialArgs = { inherit inputs; })
       ├─ home-manager.nixosModules.home-manager
       ├─ system.nix        (composition root — imports all modules, defines host.*)
       │    ├─ whitelist
       │    ├─ utils
       │    ├─ ai
       │    ├─ dev
       │    ├─ containers
       │    ├─ browser
       │    ├─ terminal
       │    ├─ files
       │    ├─ learning
       │    ├─ theme
       │    └─ desktop
       │         ├─ window-manager
       │         ├─ shell
       │         └─ wallpaper
       ├─ home/<user>        (per-user Home Manager config)
       └─ hosts/<hostname>   (hardware, hostname, locale, user, stateVersion)
```

### Adding a new module

1. Create `modules/<name>/default.nix`.
2. Add it to the `imports` list in `system.nix`.
3. If the module pulls in unfree packages, add them to
   `modules/whitelist/default.nix`.

### Adding a new host

1. Create `hosts/<hostname>/default.nix` and `hardware-configuration.nix`
   (`nixos-generate-config`), plus any host-specific `hardware.nix`.
2. Add a `nixosConfigurations.<hostname>` entry in `flake.nix`.
3. Set `users.users.${config.host.user}`, hostname, locale, timezone, and
   `system.stateVersion` in the host file.

## Module dependency graph

```
system.nix (composition root)
 ├── whitelist
 ├── utils
 ├── ai
 ├── dev
 ├── containers
 ├── browser
 ├── terminal
 ├── files
 ├── learning
 ├── theme
 └── desktop
      ├── window-manager
      ├── shell
      └── wallpaper
```