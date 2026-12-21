# barec, the minimal local-model agent harness, from its upstream repo
# (flake input `barec`, github:alexradunet/barec, which carries its flake.nix).
# Its flake ships a NixOS module, so the whole integration is importing it
# and enabling it; the module installs the flake's own package system-wide,
# the same way mistral-vibe is installed. memoryDir and agentsFile point Barec
# at shared real directories (modules/workspace.nix); modules/barec-sync.nix synchronizes them
# separately. skillsDir points at the shared global skills directory too.
{ inputs, ... }:
{
  nixos.modules.common = { ... }: {
    imports = [ inputs.barec.nixosModules.default ];
    programs.barec.enable = true;
    programs.barec.memoryDir = "/mynos/memory";
    programs.barec.agentsFile = "/mynos/agents/AGENTS.md";
    programs.barec.skillsDir = "/mynos/skills";
  };
}
