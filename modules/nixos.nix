# Top-level module of the "nixos" class.
# Declares where lower-level NixOS modules are stored, and assembles
# this flake's NixOS configurations from them.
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

  config.flake.nixosConfigurations.nixos = lib.nixosSystem {
    modules = [ config.nixos.modules.host ];
  };
}
