# Console emulator: kmscon (userspace VT via KMS) instead of the in-kernel VT.
{ ... }:
{
  nixos.modules.balaur = { pkgs, ... }: {
    services.kmscon = {
      enable = true;
      # kmscon 10.1.3 over the 10.1.2 our pinned nixpkgs ships: backported
      # fixes only, among them redrawing the frame when a pageflip fails and
      # recreating the shared HW cursor on VT activation — both visible
      # glitches on a console-only machine. nixpkgs master already packages
      # 10.1.3 with this exact src hash; drop the override once the pinned
      # revision includes it.
      # libtsm 4.8.1 over the 4.8.0 our pinned nixpkgs ships: 4.8.0 conflates
      # the mouse tracking/motion/encoding DECSET modes into shared variables,
      # so tmux's enable order (1006h first, then 1000h/1002h/1003h) leaves it
      # in VT200 mode, which drops all mouse-motion events — drag-select works
      # nowhere. 4.8.1 (PR #75) keeps the modes independent. Drop this override
      # once the pinned nixpkgs revision includes 4.8.1.
      package = (pkgs.kmscon.override {
        libtsm = pkgs.libtsm.overrideAttrs (old: {
          version = "4.8.1";
          src = pkgs.fetchFromGitHub {
            owner = "kmscon";
            repo = "libtsm";
            tag = "v4.8.1";
            hash = "sha256-hNs+GRIU2wOdzszsSycvLXba3zGqGcEPYovsFAkeWOw=";
          };
        });
      }).overrideAttrs (old: {
        version = "10.1.3";
        src = pkgs.fetchFromGitHub {
          owner = "kmscon";
          repo = "kmscon";
          tag = "v10.1.3";
          hash = "sha256-2iot/EFBMbYVIJEFV+3LBC22cbexuwQdVR6dopADRqg=";
        };
        # Local feature patch, not a backport: lowers the runtime zoom-out
        # floor from 10px to 4px, the floor the prefix+Z font toggle
        # (modules/kmscon-font-zoom.nix) zooms out to for a whole-panel
        # overview on this 3440x1440 panel. See the header of
        # ./kmscon-zoom-floor.patch; rebase it when bumping kmscon.
        # restartIfChanged=false on kmsconvt@ (NixOS module) keeps the
        # running tty1 console on the old binary across the switch.
        patches = (old.patches or [ ]) ++ [ ./kmscon-zoom-floor.patch ];
      });
      # Take the console keymap from services.xserver.xkb.
      useXkbConfig = true;
      # Console font (family name as known to fontconfig).
      config.font-name = "Hack Nerd Font Mono";
      # Explicit size instead of auto: auto picks 12px on this 3440x1440
      # panel (a 573x130 terminal), too small to read comfortably; 18px
      # (cell 10x18, 344x80) matches where Ctrl+plus zooming converges.
      # Runtime zoom shortcuts keep working on top of this.
      config.font-size = 18;
      # Scrollback buffer: the 1000-line default is tight for build logs
      # and long command output on the console.
      config.sb-size = 10000;
      # Catppuccin Mocha palette, ported from balaur-os. Shared with the tmux
      # theme in modules/tmux.conf, so console, tmux and apps agree.
      # Light variants equal the normal ones (as in the upstream scheme);
      # dark-grey is used for dim text.
      config.palette = "custom";
      config.palette-black = "69,71,90";
      config.palette-red = "243,139,168";
      config.palette-green = "166,227,161";
      config.palette-yellow = "249,226,175";
      config.palette-blue = "137,180,250";
      config.palette-magenta = "245,194,231";
      config.palette-cyan = "148,226,213";
      config.palette-light-grey = "186,194,222";
      config.palette-dark-grey = "88,91,112";
      config.palette-light-red = "243,139,168";
      config.palette-light-green = "166,227,161";
      config.palette-light-yellow = "249,226,175";
      config.palette-light-blue = "137,180,250";
      config.palette-light-magenta = "245,194,231";
      config.palette-light-cyan = "148,226,213";
      config.palette-white = "205,214,244";
      config.palette-foreground = "205,214,244";
      config.palette-background = "17,17,27";
    };

    # Hack Nerd Font Mono: terminal font with Romanian diacritics,
    # box/block drawing, braille and Nerd Font icons.
    fonts.packages = [ pkgs.nerd-fonts.hack ];
  };
}
