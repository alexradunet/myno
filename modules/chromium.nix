# Chromium, installed so it can run inside term.everything (a GUI app in a
# terminal panel next to the agent session on tty1).
# Version note: pinned nixpkgs ships 159.0.8154.112, a newer patch than the
# broad stable channel (159.0.8154.58, 2026-12-08); latest upstream is
# 160.0.8195.x (early stable). Deliberately not bumped: 160 needs either a
# nixpkgs pin update (this flake is deliberately pinned) or a from-source
# override (hours of build time). Revisit on the next pin bump.
# Deliberately not done: programs.chromium module options (default browser,
# policies) — plain package install is enough for the term.everything experiment.
{ ... }:
{
  nixos.modules.host = { pkgs, ... }: {
    users.users.alex.packages = [ pkgs.chromium ];
  };
}
