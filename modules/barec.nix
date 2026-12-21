# barec, the minimal local-model agent harness, from its upstream repo
# (flake input `barec`, github:alexradunet/barec, which carries its flake.nix).
# Its flake ships a NixOS module, so the whole integration is importing it
# and enabling it; the module installs the flake's own package system-wide,
# the same way mistral-vibe is installed. memoryDir points Barec at the shared
# /myno/memory directory — a real directory (modules/workspace.nix) that
# modules/barec-sync.nix synchronizes as its own Syncthing folder.
{ inputs, ... }:
{
  nixos.modules.common = { ... }: {
    imports = [ inputs.barec.nixosModules.default ];
    programs.barec.enable = true;
    programs.barec.memoryDir = "/myno/memory";
  };
}
