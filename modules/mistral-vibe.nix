# Mistral Vibe CLI, from the upstream github:mistralai/mistral-vibe flake.
# Its overlay provides pkgs.mistral-vibe; install it for alex so the
# `vibe` command is always available.
{ inputs, ... }:
{
  nixos.modules.common = { pkgs, ... }: {
    nixpkgs.overlays = [ inputs.mistral-vibe.overlays.default ];
    users.users.alex.packages = [ pkgs.mistral-vibe ];
  };
}
