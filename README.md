# mynos

**MY NixOS** — an absolutely minimal NixOS configuration, built to be driven entirely by AI agents.

## Philosophy

- **As few moving parts as possible.** Every file exists because it names a feature. No abstractions beyond what the dendritic pattern gives for free.
- **Fully agent-drivable.** The configuration is small, flat and predictable enough that an AI agent can read all of it, reason about all of it, and change all of it safely. Minimalism is not aesthetics here — it is the interface for the agent.
- **Cutting edge.** Tracks the latest NixOS and nixpkgs revisions and adopts new features (flake-parts, dendritic module pattern, per-package overrides) as soon as they prove themselves.

## Structure

```
flake.nix          entry point: pins inputs, auto-imports everything under ./modules
flake.lock         locked input revisions
modules/           one feature per file, auto-imported recursively (dendritic pattern)
.vibe/skills/      agent skills, e.g. check-for-updates (installed vs pinned vs latest upstream)
```

`flake.nix` contains a tiny `importTree` function: every `.nix` file under `modules/`, recursively, becomes a top-level module. File paths only name features — there is no registry, no manual import list, nothing to keep in sync.

## Workspace

Both hosts use the same workspace layout:

```text
/mynos/
├── repos/
│   ├── mynos/   # this repository
│   └── barec/  # Barec source
├── memory/     # Barec memory, a real directory
├── agents/     # Barec global AGENTS.md, a real directory
├── skills/     # Barec global skills, shared by Syncthing
└── wiki/
```

`modules/workspace.nix` creates the directories declaratively; memory and agents are real
directories, not symlinks. `modules/barec.nix` points Barec at them through
`programs.barec.memoryDir`, `programs.barec.agentsFile`, and `programs.barec.skillsDir`,
separate from the Barec config folder, which explicitly ignores `/memory` and `/skills`. The Git
checkouts remain normal mutable clones; NixOS does not own their contents. `modules/barec-sync.nix` also
shares `/mynos/wiki` and `/mynos/skills` between both hosts.
`modules/barec-sync.nix` also shares `/mynos/wiki` and `/mynos/skills` between both hosts.

## Hosts

Two NixOS configurations are assembled from the modules:

| Host     | Machine                                      | Rebuild command                          |
|----------|----------------------------------------------|------------------------------------------|
| `balaur` | Headless server (Ryzen AI 9 HX 370, Radeon 890M) | `sudo nixos-rebuild switch --flake /mynos/repos/mynos#balaur` |
| `zmeu`   | Laptop (hardware config pending install)     | `sudo nixos-rebuild switch --flake /mynos/repos/mynos#zmeu`   |

Each host is assembled from two module attributes:

- **`nixos.modules.common`** — shared across all hosts: nix settings, locale, users, sudo, networking, boot, ssh, tmux, helix, mistral-vibe, claude-code, barec.
- **`nixos.modules.<host>`** — host-specific: identity (`balaur.nix`, `zmeu.nix`), hardware scan, graphics, kmscon, llama-cpp, llama-server, remote access.

A file contributes to a host by setting `nixos.modules.<host> = { ... };` or to all hosts via `nixos.modules.common = { ... };`. Several files may contribute to the same attribute; their values merge.

### Adding a new host

1. Create `modules/<name>.nix` with `nixos.modules.<name> = { networking.hostName = "<name>"; system.stateVersion = "26.11"; nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux"; };`
2. Add `<name> = lib.nixosSystem { modules = [ config.nixos.modules.common config.nixos.modules.<name> ]; };` to `config.flake.nixosConfigurations` in `modules/nixos.nix`.
3. After installing, run `nixos-generate-config` on the new machine and port the hardware scan into `modules/<name>.nix` (or a separate `modules/<name>-hardware.nix`).

## The agent

The official AI agent for this configuration is [barec](https://github.com/alexradunet/barec) — an extremely minimal, low-footprint agent harness: one small C program that gives a local model a shell and gets out of the way. It embodies the same principle as this repo: a Unix tool, not a platform.

It is installed declaratively like any other package: `modules/barec.nix` imports the NixOS module of the `barec` flake input, which points at `github:alexradunet/barec` — the upstream repo carries the Nix packaging (`flake.nix` with the package, a dev shell, an overlay and the NixOS module).

## Rebuild

```sh
# balaur (this desktop)
sudo nixos-rebuild switch --flake /mynos/repos/mynos#balaur

# zmeu (laptop, after installation)
sudo nixos-rebuild switch --flake /mynos/repos/mynos#zmeu
```
