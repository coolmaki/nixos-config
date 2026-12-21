# Upstream fixes

## Purpose

Track fixes to pick up promptly when they reach `nixos-unstable`. Remove entries after deployment.

## nano: trackpad crash (libinput 1.33.1)

- **Symptom:** Hyprland aborts on trackpad input: `tp->tap.nfingers_down <= tp->nfingers_down`.
- **Cause:** A palm/hover touch-count bug in libinput 1.33.0.
- **Status (2026-12-21):** [Fixed upstream in 1.33.1](https://lists.freedesktop.org/hyperkitty/list/wayland-devel@lists.freedesktop.org/message/NHHUKDBHTHTM7ZQ7DUGMMP5NH7AYKG4O/); [merged into Nixpkgs](https://github.com/NixOS/nixpkgs/pull/603775), but not yet in `nixos-unstable`.
- **Action:** Once `nixos-unstable` has 1.33.1, run `nix flake update nixpkgs` and verify with `nix eval --raw '.#nixosConfigurations.nano.pkgs.libinput.version'`. Rebuild nano and log back in. Remove this entry once deployed.
