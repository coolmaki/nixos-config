# Upstream fixes

## Purpose

Track fixes to pick up when they reach `nixos-unstable`. Remove entries after temporary overrides are removed.

## Watchlist (newest first)

| Date | Host | Issue | Status | Action |
|------|------|-------|--------|--------|
| 2026-12-21 | `nano` | libinput 1.33.0 palm/hover bug crashes Hyprland on trackpad input (`tp->tap.nfingers_down <= tp->nfingers_down`). [Upstream fix](https://lists.freedesktop.org/hyperkitty/list/wayland-devel@lists.freedesktop.org/message/NHHUKDBHTHTM7ZQ7DUGMMP5NH7AYKG4O/) | 1.33.1 pinned for all hosts in `modules/desktop/window-manager/default.nix`; [merged into Nixpkgs](https://github.com/NixOS/nixpkgs/pull/603775), awaiting `nixos-unstable` | Once `nixos-unstable` includes 1.33.1, update `nixpkgs`, remove the overlay, verify the evaluated libinput version, and rebuild nano. |
