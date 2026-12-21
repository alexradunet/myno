---
name: check-for-updates
description: Load when working in the balaur NixOS config on anything package-related — before bumping or adding a package, when the user asks about updates, newer versions or new features, or when a tool warns that a newer version exists. Compares what is actually installed (flake pins plus local overrides) against the latest upstream release and proposes config changes that leverage the new features. Proposes only; edits after user confirmation.
---

# Check for updates (balaur)

Before touching any package in this repo, establish three versions and report
all three: **installed** (what the running system actually runs), **pinned**
(what the flake's locked nixpkgs provides), and **latest upstream**. Then read
the upstream changelog and propose changes that leverage new features — not
just version bumps. Propose only; wait for confirmation before editing.

## 1. What is installed

- The running system: `readlink /run/current-system`, and per-package binaries
  via `readlink -f /run/current-system/sw/bin/<pkg>` or `ls /nix/store | grep <pkg>`.
- **Always check for local overrides first.** A package with an override in
  `modules/*.nix` (e.g. `programs.tmux.package` in `modules/tmux.nix`) runs a
  different version than the pinned nixpkgs provides. Grep `modules/` for
  `overrideAttrs`, `package =` and `fetchFromGitHub` before concluding anything.
- Pinned nixpkgs version of a package:
  `nix eval --raw nixpkgs#<pkg>.version` (evaluates against the flake's lock).
- The locked nixpkgs revision and date: `nix flake metadata /home/alex/balaur`
  or `flake.lock`. The flake is **deliberately pinned** ("so the first rebuild
  changes nothing") — do not run `nix flake update` or suggest it without
  explicit user approval; prefer targeted overrides.
- Running processes: `readlink /proc/<pid>/exe` shows which store path a live
  process (e.g. the tmux server) actually runs — a reboot or service restart
  may be needed after a bump.
- `tmux` commands are denylisted in this environment. Never invoke tmux;
  verify its version via store paths and `/proc/<pid>/exe`.

## 2. Latest upstream

- Use the GitHub connector (`get_file_contents` with `ref: refs/tags/<tag>`,
  `issue_read`, `search_issues`) and `web_search`. **Verify tags exist** by
  fetching a version-bearing file at the ref (`meson.build`, `configure.ac`,
  `Cargo.toml`) — do not assume a version from a web summary alone.
- Read the changelog at the latest tag (`CHANGES`, `NEWS.md`, release notes),
  not just the version number. Look for **breaking changes**: config format
  changes, renamed options, removed dependencies, new build requirements
  (e.g. kmscon 11.0.0-rc.1 moved to `kmscon.toml`, vendored libtsm as Rust and
  dropped pango — and nixpkgs has no packaging or module support for it).
- Check whether **nixpkgs master** already packages the newer version before
  writing an override: fetch `pkgs/by-name/<first-two>/<name>/package.nix`
  and the relevant `nixos/modules/**` module from `NixOS/nixpkgs` master.
  A version bump that needs NixOS module changes (config format, service
  units) is a project, not an override — say so.

## 3. Propose leveraging new features

- When upstream is newer, read what the new version adds and map it onto this
  config: new options for `modules/tmux.conf`, `modules/kmscon.nix`, helix,
  etc. Propose concrete edits with the reasoning, e.g. "3.8 added `theme` and
  `@`-prefixed terminal-features; propose adding X to tmux.conf because Y".
- Override pattern (see `modules/tmux.nix`): `pkg.overrideAttrs` with
  `version` + `src = pkgs.fetchFromGitHub { owner; repo; tag; hash; }`.
  Upstream tags may lack a `v` prefix — check. Get the hash by building once
  with `hash = pkgs.lib.fakeHash;` and copying the "got:" hash from the
  mismatch error, then rebuild to confirm it compiles.
- Verify any change end-to-end before proposing it as done:
  `nix build .#nixosConfigurations.balaur.config.<attr>` for the package, and
  `nixos-rebuild build --flake .#balaur` for the whole system.

## 4. Applying (only with explicit approval)

- This session runs **inside the console being reconfigured** (kmscon on tty1
  → tmux → vibe). Before any `switch`, run
  `sudo -n nixos-rebuild dry-activate --flake .#balaur` and check the unit list:
  if kmscon, getty or the tmux server would restart, warn the user first.
- The working invocation is
  `sudo -n nixos-rebuild switch --flake /home/alex/balaur#balaur`
  (plain `nixos-rebuild switch` without `--flake` and without sudo fails:
  it ignores the flake and activation needs root via systemd-run).
- Never commit or push without being asked. Commit style: short imperative
  subject line, body explains why; co-authored by Mistral Vibe.

## Repo conventions

- Dendritic pattern: every `.nix` under `modules/` is auto-imported; file
  paths name features. Hosts are assembled from `nixos.modules.common`
  (shared) + `nixos.modules.<host>` (specific: `balaur`, `zmeu`).
  Modules that need `pkgs` use `nixos.modules.common = { pkgs, ... }: { ... }`
  or `nixos.modules.balaur = { pkgs, ... }: { ... }`.
- Settings with dedicated NixOS options live in `modules/*.nix`; raw program
  config lives in sibling files (`tmux.conf`) pulled in via `builtins.readFile`.
- Comments explain *why*, including what was deliberately not done.
