# term.everything: run GUI apps inside the terminal. A from-scratch Wayland
# compositor (Go + a smidge of C) that renders app frames through chafa:
# sixel/kitty/iterm2 pixel modes where the terminal supports them, plain
# symbol art (what kmscon and stock tmux get) otherwise. Beta upstream:
# their roadmap says "Term some things" — many apps may fail to launch.
#
# Not in nixpkgs (checked pkgs/by-name/te on master), so packaged here from
# the upstream tag, like the tmux 3.8a override. go.mod declares zero Go
# dependencies (vendorHash = null), but the framebuffertoansi package
# cgo-links against chafa and glib-2.0 for terminal capability detection
# and rendering, hence CGO_ENABLED and the buildInputs. Upstream tags carry
# no "v" prefix. Drop this package once nixpkgs gains one.
#
# Deliberately not done: no GUI app is installed alongside it (nothing in
# this console-only config to "term" yet), and X11 apps would additionally
# need xwayland at runtime (upstream's --xwayland flag).
{ ... }:
{
  nixos.modules.host = { pkgs, ... }: {
    users.users.alex.packages = [
      (pkgs.buildGoModule rec {
        pname = "term-everything";
        version = "0.7.8";
        src = pkgs.fetchFromGitHub {
          owner = "mmulet";
          repo = "term.everything";
          tag = version;
          hash = "sha256-K3KijXitpxahTxdFmzUk6jEHG1ERBj7oxwweG97kUAo=";
        };
        vendorHash = null; # go.mod declares zero dependencies
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.chafa pkgs.glib ];
        env.CGO_ENABLED = 1;
        preBuild = "go generate ./wayland";
        subPackages = [ "." ]; # skip the wayland/generate helper binary
        postInstall = ''
          mv $out/bin/term.everything $out/bin/term-everything
        '';
        doCheck = false; # upstream ships no tests
        meta = {
          description = "Run any GUI app in the terminal (Wayland compositor rendering via chafa)";
          homepage = "https://github.com/mmulet/term.everything";
          license = pkgs.lib.licenses.agpl3Only;
          mainProgram = "term-everything";
          platforms = pkgs.lib.platforms.linux;
        };
      })
    ];
  };
}
