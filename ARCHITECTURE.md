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
- `shell/` — Quickshell (config under its `config/`) and the `qslock` PAM service.
  `config/components/LockScreen.qml` is the reusable password/clock/status UI,
  with its state machine and tests beside it. `config/SessionLock/` wraps that
  UI with `WlSessionLockSurface` and PAM to unlock the current session.
  `config/greeter.qml` enters `config/Greeter/` at the Quickshell config root
  so shared imports remain in scope. It runs the same UI under greetd/Cage,
  authenticating through Quickshell's greetd service and launching the
  Hyprland/UWSM session. The
  greeter reads its QML from the Nix store, not the user's Home Manager symlink.
- `wallpaper/` — Wallpapers and packaging for the commands in root `scripts/`:
  `set-wallpaper` for manual changes and `start-wallpaper` for startup. The
  latter starts `awww-daemon`, waits until `awww query` advertises an output,
  then sets the initial wallpaper without relying on a fixed startup sleep.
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

`modules/desktop/default.nix` is the glue: greetd, graphics, polkit, and
upower. `modules/desktop/shell/default.nix` packages `scripts/start-greeter.sh`
to launch Cage and a separate Quickshell greeter. Greeter output is sent to the
journal as `quickshell-greeter`; if the graphical command exits with an error, the same
greetd session falls back to the text-only `agreety` login. The existing
Hyprland/UWSM session starts only after greetd authentication.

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
