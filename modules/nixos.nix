# Top-level module of the "nixos" class.
# Declares where lower-level NixOS modules are stored, and assembles
# this flake's NixOS configurations from them.
#
# Each host is assembled from two module attributes:
#   nixos.modules.common  — shared across all hosts
#   nixos.modules.<name>  — host-specific (balaur, zmeu, ...)
{ inputs, config, ... }:
let
  lib = inputs.nixpkgs.lib;
in
{
  options.nixos.modules = lib.mkOption {
    type = lib.types.attrsOf lib.types.deferredModule;
    default = { };
    description = "Named NixOS modules. Several files may contribute to the same name; their values merge.";
  };

  config.flake.nixosConfigurations = {
    balaur = lib.nixosSystem {
      modules = [
        config.nixos.modules.common
        config.nixos.modules.balaur
      ];
    };
    zmeu = lib.nixosSystem {
      modules = [
        config.nixos.modules.common
        config.nixos.modules.zmeu
      ];
    };
  };
}
