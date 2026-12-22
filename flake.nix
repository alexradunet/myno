# Entry point. Every other .nix file in this flake (under ./modules)
# is a top-level module of the dendritic pattern, auto-imported below.
{
  description = "NixOS configurations of alex — balaur (headless server) and zmeu (laptop) — dendritic pattern";

  inputs = {
    # Pinned to the exact revision this machine currently runs,
    # so the first rebuild from here changes nothing.
    nixpkgs.url = "github:NixOS/nixpkgs/278fc0985ac9e8660f513971a9192699f0b63dd1";
    # Newer nixpkgs revision used only for claude-code, so it can move
    # ahead of the system pin (this rev ships claude-code 2.1.354).
    nixpkgs-claude.url = "github:NixOS/nixpkgs/d022070fc88bfeedd76055b831a9edb7cea74d7e";
    flake-parts.url = "github:hercules-ci/flake-parts";
    # Mistral Vibe CLI, pinned from the upstream repo's own flake.
    mistral-vibe.url = "github:mistralai/mistral-vibe";
    # barec, the minimal agent harness this config is built around, from its
    # upstream repo, which carries its Nix packaging (flake.nix with the
    # package, dev shell, overlay and NixOS module). It follows this flake's
    # nixpkgs, so no second nixpkgs is locked.
    barec.url = "github:alexradunet/barec/113578c3af3d54b2cda191c2ea4b21709b726108";
    barec.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ flake-parts, ... }:
    let
      lib = inputs.nixpkgs.lib;
      # Trivial automatic importing: every .nix file under ./modules,
      # recursively, is a top-level module. File paths only name features.
      importTree = dir:
        let
          entries = builtins.readDir dir;
          files = lib.filterAttrs (n: v: v == "regular" && lib.hasSuffix ".nix" n) entries;
          dirs = lib.filterAttrs (n: v: v == "directory") entries;
        in
        (map (n: dir + "/${n}") (builtins.attrNames files)) ++
        (lib.concatMap importTree (map (n: dir + "/${n}") (builtins.attrNames dirs)));
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = importTree ./modules;
    };
}
