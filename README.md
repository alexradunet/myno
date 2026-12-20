# myno

**My NixOS** — an absolutely minimal NixOS configuration, built to be driven entirely by AI agents.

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

## The agent

The official AI agent for this configuration is [barec](https://github.com/alexradunet/barec) — an extremely minimal, low-footprint agent harness: one small C program that gives a local model a shell and gets out of the way. It embodies the same principle as this repo: a Unix tool, not a platform.

It is installed declaratively like any other package: `modules/barec.nix` applies the overlay of the `barec` flake input, which points at the sibling checkout `/home/alex/barec` (that checkout carries the Nix packaging — `flake.nix` with the package, a dev shell and the overlay — until it is pushed upstream and the input can switch to `github:alexradunet/barec`).

## Rebuild

```sh
sudo nixos-rebuild switch --flake .#
```
