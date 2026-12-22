# Claude Code CLI, installed for alex on both hosts from pinned nixpkgs.
# Authentication and credentials remain host-local in Claude's own config.
{ ... }:
{
  nixos.modules.common = { pkgs, ... }: {
    users.users.alex.packages = [ pkgs.claude-code ];
  };
}
