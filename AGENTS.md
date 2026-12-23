# AGENTS.md

NixOS flake configuration for two personal machines. **Not a software project** —
no build/run/test cycle. Changes are applied on the target machine via
`nixos-rebuild switch --flake .#<host>`.

## Quick orientation

| File | Role |
|------|------|
| `flake.nix` | Entry point — flake inputs and `nixosConfigurations` per host |
| `system.nix` | Composition root — imports every module, defines `host.*` options |
| `hosts/<name>/` | Per-machine definitions (hardware, bootloader, locale) |
| `modules/<name>/` | Feature modules — all packages, services, and Home Manager config |
| `scripts/` | Shell scripts packaged as commands by feature modules |
| `IDEAS.md` | Future improvements; not a description of implemented features |

## Architecture

```
flake.nix
 └─ nixosSystem <host>
      ├─ home-manager.nixosModules.home-manager
      └─ system.nix (composition root)
           ├─ whitelist        — unfree/insecure license whitelisting
           ├─ tools            — CLI tools (ripgrep, fd, fastfetch, unzip)
           ├─ dev              — dev tools (Git with Delta diffs) and language support (QML via qmlls)
           ├─ vpn              — Proton VPN via on-demand wg-quick (sops-nix secrets)
           ├─ virtualization
           │    ├─ containers  — podman
           │    └─ vm          — Windows 11 VM (dockur/windows via podman+KVM)
           └─ desktop
                ├─ window-manager — Hyprland (dwindle default, togglable `focus-center` layout)
                ├─ shell          — Quickshell greeter, session lock + qslock PAM
                ├─ wallpaper      — wallpapers + awww daemon
                ├─ browser        — zen-browser
                ├─ terminal       — zsh, starship, foot, ghostty
                ├─ files          — yazi file manager
                ├─ theme          — catppuccin-gtk
                ├─ editor         — vscode
                ├─ apps           — obsidian, projectlibre
                ├─ audio          — pipewire
                ├─ cursor         — capitaine-cursors
                ├─ fonts          — nerd-fonts, apple-fonts
                ├─ clipboard      — wl-clipboard, cliphist
                ├─ bluetooth      — bluetooth
                └─ controls
                     ├─ media      — playerctl
                     └─ brightness — brightnessctl
```

## Hosts

| Host | System | Bootloader | Notes |
|------|--------|------------|-------|
| `latte` | x86_64-linux | GRUB (EFI) | Desktop |
| `nano` | x86_64-linux | systemd-boot | Apple T2 MacBook Pro (`nixos-hardware.apple-t2`) |

The window-manager module temporarily overrides libinput to 1.33.1 for all
hosts to avoid a trackpad crash. Remove it once `nixos-unstable` includes the
fix (tracked in `UPSTREAM_FIXES.md`).

Build: `sudo nixos-rebuild switch --flake .#nano` or `sudo nixos-rebuild switch --flake .#latte`.

Boot login uses greetd/Cage to run `modules/desktop/shell/config/greeter.qml`
as a separate Quickshell instance; its implementation lives in `config/Greeter/`.
It authenticates through greetd and starts
the Hyprland/UWSM session only after success. The greeter QML is installed in
the Nix store because the `greeter` user cannot depend on the user's Home
Manager config symlink. `modules/desktop/shell/default.nix` packages
`scripts/start-greeter.sh` unchanged as the greeter launcher and passes the
host-specific environment variables from the greetd command. Cage and
Quickshell logs go to the journal under `quickshell-greeter`. If it exits
nonzero, the launcher falls back to greetd's text-only `agreety` with the
same session command.
`modules/desktop/shell/config/components/LockScreen.qml` owns the reusable UI;
its state machine, events, and tests live alongside it. The separate
`config/SessionLock/SessionLock.qml` handles `qslock` PAM and Wayland session
locking. No loading animations or transitions have been added yet.
`modules/desktop/wallpaper/default.nix` packages the scripts in
`scripts/start-wallpaper.sh` and `scripts/set-wallpaper.sh` as commands.
`start-wallpaper` starts `awww-daemon`, waits until `awww query` lists an output,
and runs `set-wallpaper 1`; manual wallpaper selection uses `set-wallpaper`.
Startup retries only while needed, with an error if the daemon exits or stays
unavailable, rather than a fixed sleep before every wallpaper change.

## Flake inputs

| Input | URL | Notes |
|-------|-----|-------|
| nixpkgs | `github:nixos/nixpkgs/nixos-unstable` | |
| nixos-hardware | `github:nixos/nixos-hardware` | Apple T2 for nano |
| home-manager | `github:nix-community/home-manager` | follows nixpkgs |
| zen-browser | `github:0xc000022070/zen-browser-flake` | follows nixpkgs, home-manager |
| awww | `git+https://codeberg.org/LGFae/awww` | Wallpaper daemon |
| apple-fonts | `github:Lyndeno/apple-fonts.nix` | SF fonts |

## Proton VPN

`modules/vpn/default.nix` defines an **on-demand** `wg-quick-proton.service`
with a private key decrypted by sops-nix. It must not start at boot. `Super+G`
starts/stops the service via systemd/polkit; the Quickshell bar watches
`/run/vpn-status` for tunnel up/down events. This status does not verify a
successful WireGuard handshake. Check `sudo wg show proton` and the external IP
when diagnosing connectivity. There is currently **no kill switch**, and VPN
DNS and IPv6 routing need separate verification before relying on it for privacy.
The old `networking.wireguard.interfaces.proton` configuration must not be
restored: its generated target autostarted and its peer replaced the main
default route.

## Conventions

- **All modules always active.** `system.nix` imports every module unconditionally —
  no per-module enable flags.
- **Home Manager config** is set via `home-manager.users.${config.host.user}.*`
  in module `default.nix` files. The user is set per-host in `flake.nix`
  (`host.user = "maki"`).
- **Unfree/insecure packages** must be whitelisted in
  `modules/whitelist/default.nix`. If a module introduces a new unfree package,
  add it there.
- **Hardware config** lives in `hosts/<hostname>/hardware-configuration.nix`
  (generated by `nixos-generate-config`) and optional
  `hosts/<hostname>/hardware.nix` for manual tweaks.
- **Out-of-store symlinks** use `config.host.repo` (defaults to
  `/home/<user>/nixos-config`) to symlink live repo files into the Home Manager
  home. Used by hypr, quickshell, terminal config, etc.

## How to add a module

1. Create `modules/<name>/default.nix` (or `modules/desktop/<name>/default.nix`
   for desktop submodules).
2. Add to the `imports` list in `system.nix` (top-level) or
   `modules/desktop/default.nix` (desktop submodule).
3. If the module pulls in unfree packages, add them to
   `modules/whitelist/default.nix`.

## How to add a host

1. Create `hosts/<hostname>/` with `default.nix` and `hardware-configuration.nix`
   (run `nixos-generate-config` on the target machine).
2. Add a `nixosConfigurations.<hostname>` entry in `flake.nix` — add to the list
   in `mkNixosConfigurations`, setting `system`, `name`, and `extraModules`.
3. Set `users.users.<user>`, hostname, locale, timezone, and `system.stateVersion`
   in the host's `default.nix`.

## Windows 11 VM

A Windows 11 VM via [dockur/windows](https://github.com/dockur/windows) running in
podman with KVM acceleration. Defined in `modules/virtualization/vm/default.nix`.

### Commands

```sh
w11-start    # Start the VM (first run downloads ~8 GB and installs Windows 11)
w11-status   # Check status
w11-stop     # Graceful shutdown
```

### First-run setup

First run downloads the Windows 11 ISO and runs an unattended install. Watch
progress at `http://127.0.0.1:8006` in a browser (~10-15 minutes). Once the
Windows desktop appears, connect via RDP.

### RDP

```sh
xfreerdp /v:127.0.0.1:3389 /u:maki /p:windows /cert:ignore +clipboard /dynamic-resolution
```

### Storage

| Path | Purpose |
|------|---------|
| `~/.local/share/windows11/` | VM disk image (sparse qcow2) |
| `~/Windows/` | Shared folder (bidirectional) |

### Configuration

Edit `modules/virtualization/vm/default.nix` to change:

| Env | Default | Description |
|-----|---------|-------------|
| `RAM_SIZE` | 8G | VM memory |
| `CPU_CORES` | 4 | vCPU count |
| `DISK_SIZE` | 64G | Virtual disk size |
| `PASSWORD` | windows | RDP login password |

### Recreating

```sh
w11-stop
podman rm windows11
w11-start
```

The VM disk (`~/.local/share/windows11/`) persists across recreates.

## Rules

- **Never run `nixos-rebuild`** — changes are applied on the target machine,
  not the machine where you're editing this repo.
- **Never edit `hardware-configuration.nix`** — it is generated by
  `nixos-generate-config`. Only modify `hardware.nix` for manual hardware tweaks.
- **Unfree packages must be whitelisted** — add them to
  `modules/whitelist/default.nix`.
- **Keep documentation in sync** — when you add, remove, or restructure modules,
  hosts, or features, update `AGENTS.md` and/or `ARCHITECTURE.md` to reflect the
  change. These files are the source of truth for navigating and understanding
  this repo.
