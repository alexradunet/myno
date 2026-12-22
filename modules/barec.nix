# barec, the minimal agent harness for OpenAI-compatible models. Its repo
# (flake input `barec`, github:alexradunet/barec) is plain source without Nix
# files, so the package, the NixOS module and the dev shell live here.
# To update it, change the revision in flake.nix.
#
# memoryDir and agentsFile point Barec at shared real directories
# (modules/workspace.nix); modules/barec-sync.nix synchronizes them
# separately. skillsDir points at the shared global skills directory too.
{ inputs, lib, ... }:
let
  # The version lives in one place, src/barec.h.
  version =
    let
      lines = lib.splitString "\n" (builtins.readFile "${inputs.barec}/src/barec.h");
      define = lib.findFirst (lib.hasPrefix "#define BAREC_VERSION ") "" lines;
    in
    builtins.head (builtins.match ''#define BAREC_VERSION "([^"]+)".*'' define);

  mkBarec = pkgs: pkgs.stdenv.mkDerivation {
    pname = "barec";
    inherit version;
    src = inputs.barec;
    # libcurl and readline are the only dependencies that are not vendored.
    buildInputs = [ pkgs.curl pkgs.readline ];
    makeFlags = [ "PREFIX=$(out)" ];
    # `make check`: barec's source rules. Its tests wait on timeouts, and a
    # busy machine must not fail an install.
    doCheck = true;
    meta = {
      description = "An agent for OpenAI-compatible models: one small C program that gives the model a shell";
      homepage = "https://github.com/alexradunet/barec";
      license = lib.licenses.mit;
      mainProgram = "barec";
    };
  };
in
{
  perSystem = { pkgs, ... }: {
    packages.barec = mkBarec pkgs;
    # NixOS has no /usr/include: `nix develop /mynos/repos/mynos#barec` in a
    # barec checkout gives its plain `make` the compiler and the headers.
    devShells.barec = pkgs.mkShell {
      packages = [ pkgs.gcc pkgs.gnumake pkgs.curl pkgs.readline ];
    };
  };

  nixos.modules.common = { config, pkgs, ... }:
    let
      cfg = config.programs.barec;
      pathOption = description: lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        inherit description;
      };
      variables = lib.filterAttrs (_: value: value != null) {
        BAREC_MEMORY_DIR = cfg.memoryDir;
        BAREC_AGENTS_FILE = cfg.agentsFile;
        BAREC_SKILLS_DIR = cfg.skillsDir;
      };
      wrapped = pkgs.runCommand "barec-wrapper"
        { nativeBuildInputs = [ pkgs.makeWrapper ]; inherit (cfg.package) meta; }
        ''
          mkdir -p $out/bin
          makeWrapper ${lib.getExe cfg.package} $out/bin/barec \
            ${lib.concatStringsSep " " (lib.mapAttrsToList
              (name: value: "--set ${name} ${lib.escapeShellArg value}") variables)}
        '';
    in
    {
      options.programs.barec = {
        enable = lib.mkEnableOption "barec, the minimal agent for OpenAI-compatible models";
        package = lib.mkOption {
          type = lib.types.package;
          default = mkBarec pkgs;
          defaultText = lib.literalMD "barec built from the `barec` flake input";
          description = "The barec package to install system-wide.";
        };
        memoryDir = pathOption "Absolute runtime path for Barec memory. Null keeps the config folder's memory/.";
        agentsFile = pathOption "Absolute runtime path for global instructions. Null keeps the config folder's AGENTS.md.";
        skillsDir = pathOption "Absolute runtime path for global skills. Null keeps the config folder's skills/.";
      };
      config = {
        environment.systemPackages = lib.mkIf cfg.enable [ wrapped ];
        programs.barec = {
          enable = true;
          memoryDir = "/mynos/memory";
          agentsFile = "/mynos/agents/AGENTS.md";
          skillsDir = "/mynos/skills";
        };
      };
    };
}
