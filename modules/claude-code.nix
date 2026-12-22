# Claude Code CLI, installed for alex on both hosts.
# Taken from the separate nixpkgs-claude input so it can be bumped
# independently of the system nixpkgs pin.
# Authentication and credentials remain host-local in Claude's own config.
{ inputs, ... }:
{
  nixos.modules.common = { pkgs, ... }:
    let
      pkgsClaude = import inputs.nixpkgs-claude {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };
    in
    {
      users.users.alex.packages = [ pkgsClaude.claude-code ];
    };
}
