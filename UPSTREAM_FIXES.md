# Upstream fixes

## Purpose

Track fixes to pick up promptly when they reach `nixos-unstable`. Remove entries after deployment.

## Watchlist (newest first)

| Date | Host | Issue | Status | Action |
|------|------|-------|--------|--------|
| 2026-12-21 | `nano` | libinput 1.33.0 palm/hover bug crashes Hyprland on trackpad input (`tp->tap.nfingers_down <= tp->nfingers_down`). [Upstream fix](https://lists.freedesktop.org/hyperkitty/list/wayland-devel@lists.freedesktop.org/message/NHHUKDBHTHTM7ZQ7DUGMMP5NH7AYKG4O/) | 1.33.1 [merged into Nixpkgs](https://github.com/NixOS/nixpkgs/pull/603775); awaiting `nixos-unstable` | Once available, run `nix flake update nixpkgs`; check `nix eval --raw '.#nixosConfigurations.nano.pkgs.libinput.version'` is at least 1.33.1; rebuild nano and log back in. |
