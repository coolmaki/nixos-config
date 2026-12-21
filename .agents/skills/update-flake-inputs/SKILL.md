---
name: Update Flake Inputs
description: Audit and safely update all flake inputs and configured packages in this NixOS repo, checking both hosts and reporting breaking-change risks.
---

# Update this repo's flake inputs

Use this workflow for an all-input update unless the user specifies a smaller
scope. Read `AGENTS.md`, `flake.nix`, and the relevant modules first. This repo
configures `latte` and `nano`; `nano` uses Apple T2 hardware. No system switch
or `nixos-rebuild` is permitted.

## Guardrails

- **Get explicit approval before changing `flake.lock` or configuration.** A
  proposed lockfile in `/tmp/opencode` is not an approved repo change.
- Do not edit generated `hosts/*/hardware-configuration.nix`, reset user work,
  commit automatically, or run `nixos-rebuild`. Do not run actual system builds
  unless separately authorized; the default is evaluation plus build dry-runs.
- Treat evaluation and dry-runs as necessary but not sufficient: neither proves
  that the Apple T2 kernel, VPN routing, display, or VM works on real hardware.
- Prefer local Nix/Git commands and versioned upstream source/release notes for
  evidence. Use web search only to fill a specific gap, not to guess versions.
- If a tool's CLI has changed, check `nix flake update --help`, `nix eval --help`,
  and `nix build --help` rather than assuming these examples still apply.

## 1. Baseline and preview (no repo modifications)

From the repository root, inspect `git status --short`, `flake.nix`, and
`flake.lock`. Record `sha256sum flake.lock` and note any existing changes. Git
flake references such as `.#...` omit untracked files; use an explicit
`path:$repo` reference with `--impure` for evaluations when local modules are
untracked. Do not stage or overwrite someone else's changes to work around this.

Use a unique temporary directory (do not remove unrelated temporary files):

```sh
repo="$(git rev-parse --show-toplevel)"
tmp="$(mktemp -d /tmp/opencode/flake-update.XXXXXX)"
candidate="$tmp/flake.lock"
nix flake update --impure --flake "path:$repo" \
  --reference-lock-file "$repo/flake.lock" \
  --output-lock-file "$candidate"
node "$repo/.agents/skills/update-flake-inputs/scripts/compare-locks.mjs" \
  "$repo/flake.lock" "$candidate"
```

`nix flake update` without input names proposes updates to **all** inputs. The
helper reports root inputs separately from transitive nodes; do not confuse a
transitive `nixpkgs` entry with the root `nixpkgs` input. `git diff --no-index
-- flake.lock "$candidate"` can provide additional detail (exit status 1 means
the files differ, not a failed update).

## 2. Compare configured packages and validate both hosts

For **both** the original lockfile and the candidate, run the following with
`lock` set to the absolute path of that file and `host` set to `latte`, then
`nano`. Retain output separately in `$tmp` for comparison:

```sh
nix eval --impure --no-update-lock-file --reference-lock-file "$lock" \
  --raw "path:$repo#nixosConfigurations.$host.config.system.build.toplevel.drvPath"
nix eval --impure --no-update-lock-file --reference-lock-file "$lock" \
  --json "path:$repo#nixosConfigurations.$host.config.environment.systemPackages" \
  --apply 'ps: builtins.map (p: { name = p.name or "unknown"; version = p.version or null; }) ps'
```

Compare the JSON outputs with `diff -u` or a targeted script. That list covers
**direct system packages, including NixOS defaults**, not a full closure;
report the packages configured by this repo rather than every default. Also
inspect `modules/**/*.nix` and
`hosts/**/*.nix` for referenced packages, Home Manager programs and packages,
services, and packages from non-nixpkgs inputs. Query important individual
package versions with `nix eval --reference-lock-file "$lock" ...` rather
than inferring them from a lockfile revision. Include Git/Delta, Helix,
`qt6.qtdeclarative`/`qmlls`, Zen, Quickshell, awww, fonts, Podman, and VM tools
when affected. Do not claim a complete closure comparison.

After successful evaluation, dry-run the candidate for **each** host:

```sh
nix build --dry-run --no-link --impure --no-update-lock-file \
  --reference-lock-file "$candidate" \
  "path:$repo#nixosConfigurations.$host.config.system.build.toplevel"
```

Classify evaluation errors, missing substitutes/builds reported by dry-run,
and actual build failures separately. A dry-run does not compile or install.

## 3. Investigate risks and request approval

Check option/attribute changes, build failures, and release notes for changed
inputs. Prioritize:

- `nixpkgs` with Home Manager, `sops-nix`, and the unfree/insecure whitelist in
  `modules/whitelist/default.nix`;
- `nixos-hardware` Apple T2 boot/kernel/firmware on `nano`;
- `modules/vpn/default.nix`: Proton wg-quick must remain **on-demand** and must
  not replace the main default route at boot; status-file behavior is not a
  handshake check;
- Zen's Home Manager module, awww's package output, apple-fonts' package
  outputs, Hyprland/Quickshell integration, and the Windows Podman/KVM VM;
- Delta's actual updated version and its TUI syntax (`delta --tui` on the old
  0.21.2 lock); adjust Git integration only if the new version requires it.

Present the findings **before approval**, with evidence or a stated unknown:

| Input (direct/transitive) | Locked before → proposed | Hosts | Risk / evidence | Status |
| --- | --- | --- | --- | --- |
| ... | ... | ... | ... | unchanged / pass / warning / blocked |

| Configured package / feature | Before → proposed | Hosts | Compatibility issue / evidence | Check |
| --- | --- | --- | --- | --- |
| ... | ... | ... | ... | pass / warning / blocked / not checked |

Summarize unresolved risks and ask the user explicitly whether to apply the
**reviewed candidate**. If either host fails evaluation, stop and propose fixes
instead of claiming the update is safe.

## 4. Only after approval

Check `git status --short` again and verify the original `flake.lock` hash has
not changed since the baseline. If it has, stop and generate a fresh candidate;
never overwrite concurrent edits. Apply the exact reviewed candidate to
`flake.lock`, make only approved compatibility changes, and rerun both-host
evaluation and dry-runs. Run `git diff --check` and update `AGENTS.md` and/or
`ARCHITECTURE.md` if modules, features, or usage instructions changed. End with
the two tables above, any remaining limitations, and manual target-machine
verification steps. **Never run `nixos-rebuild`.**
