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

- `window-manager/` — Hyprland compositor (config under its `config/`).
- `shell/` — Quickshell (config under its `config/`), the `qslock` PAM service,
  and a greetd greeter using the same `LockScreen/Lock.qml` UI as the session lock.
- `wallpaper/` — Wallpapers, the `awww` daemon, `set-wallpaper`, and the
  readiness-aware `start-desktop-wallpaper` startup command.
- `browser/` — Web browser (zen-browser).
- `terminal/` — Shell (zsh), prompt (starship), terminal emulators (foot, ghostty).
- `files/` — File manager and preview tools (yazi).
- `theme/` — System theming (catppuccin-gtk).
- `editor/` — GUI editor (vscode).
- `apps/` — General-purpose GUI applications (obsidian, projectlibre).
- `audio/` — Sound server (pipewire with PulseAudio compatibility).
- `cursor/` — Cursor theme (capitaine-cursors, XCURSOR variables).
- `fonts/` — Font packages (nerd-fonts).
- `clipboard/` — Clipboard management (wl-clipboard, cliphist).
- `controls/` — Media and brightness controls (playerctl, brightnessctl).

`modules/desktop/default.nix` is the glue: graphics, polkit, and upower.
`modules/desktop/shell/default.nix` starts greetd with Cage and a separate
Quickshell greeter loaded from the Nix store (the greeter user cannot read the
user's out-of-store Home Manager symlink). Authentication starts the existing
Hyprland UWSM session. The desktop Quickshell entry point shows a full-screen
`DesktopSplash` until the bar is created and `awww` accepts the wallpaper, then
fades the splash away. This is a new session, so a brief blank compositor
handoff between the greeter and desktop remains possible. The session lock
uses `WlSessionLockSurface` and PAM; it never unlocks via the splash.

### Virtualization module

The `virtualization` module groups container and VM runtimes:

- `containers/` — Podman container runtime.
- `vm/` — Windows 11 VM via [dockur/windows](https://github.com/dockur/windows)
  running inside podman with KVM acceleration. Provides `w11-start`,
  `w11-stop`, and `w11-status` scripts. Accessed via RDP.

### VPN module

`modules/vpn/` defines an on-demand `wg-quick-proton.service` with a private
key decrypted by sops-nix. `autostart = false` keeps it out of the boot path.
Hyprland's `Super+G` bind toggles the service through systemd/polkit, and
Quickshell watches `/run/vpn-status` for tunnel up/down. Service state does not
prove a WireGuard handshake; DNS and IPv6 must be checked separately. There is
no kill switch.

### Data flow

```
flake.nix
  └─ nixosSystem <host>   (specialArgs = { inherit inputs; })
       ├─ home-manager.nixosModules.home-manager
       ├─ system.nix        (composition root — imports all modules, defines host.*)
       │    ├─ whitelist
       │    ├─ tools
       │    ├─ dev
       │    │    ├─ c
       │    │    ├─ dotnet
       │    │    ├─ editor
       │    │    ├─ markdown
       │    │    ├─ nodejs
       │    │    ├─ qml (qt6.qtdeclarative provides qmlls)
       │    │    └─ zig
       │    ├─ vpn
       │    ├─ virtualization
       │    │    ├─ containers
       │    │    └─ vm
       │    └─ desktop
       │         ├─ window-manager
       │         ├─ shell
       │         ├─ wallpaper
       │         ├─ browser
       │         ├─ terminal
       │         ├─ files
       │         ├─ theme
       │         ├─ editor
       │         ├─ apps
       │         ├─ audio
       │         ├─ cursor
       │         ├─ fonts
       │         ├─ clipboard
       │         └─ controls
       │              ├─ media
       │              └─ brightness
       ├─ home/<user>        (per-user Home Manager config)
       └─ hosts/<hostname>   (hardware, hostname, locale, user, stateVersion)
```

### Adding a new module

1. Create `modules/<name>/default.nix` (or `modules/desktop/<name>/default.nix`
   for desktop submodules).
2. Add it to the `imports` list in `system.nix` (top-level) or
   `modules/desktop/default.nix` (desktop submodule).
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
 ├── tools
 ├── dev
 │    ├── c
 │    ├── dotnet
 │    ├── editor
 │    ├── markdown
 │    ├── nodejs
 │    ├── qml (qt6.qtdeclarative provides qmlls)
 │    └── zig
 ├── vpn
 ├── virtualization
 │    ├── containers
 │    └── vm
 └── desktop
      ├── window-manager
      ├── shell
      ├── wallpaper
      ├── browser
      ├── terminal
      ├── files
      ├── theme
      ├── editor
      ├── apps
      ├── audio
      ├── cursor
      ├── fonts
      ├── clipboard
      └── controls
           ├── media
           └── brightness
```
