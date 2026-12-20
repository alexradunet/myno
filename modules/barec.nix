# barec, the minimal local-model agent harness, from the sibling checkout
# (flake input `barec`, path:/home/alex/barec, which carries its flake.nix). Its
# overlay provides pkgs.barec; install it for alex so the `barec` command
# is always available, the same way mistral-vibe is installed.
{ inputs, ... }:
{
  nixos.modules.host = { pkgs, ... }: {
    nixpkgs.overlays = [ inputs.barec.overlays.default ];
    users.users.alex.packages = [ pkgs.barec ];
  };
}
