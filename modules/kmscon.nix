# Console emulator: kmscon (userspace VT via KMS) instead of the in-kernel VT.
{ ... }:
{
  nixos.modules.host = { pkgs, ... }: {
    services.kmscon = {
      enable = true;
      # libtsm 4.8.1 over the 4.8.0 our pinned nixpkgs ships: 4.8.0 conflates
      # the mouse tracking/motion/encoding DECSET modes into shared variables,
      # so tmux's enable order (1006h first, then 1000h/1002h/1003h) leaves it
      # in VT200 mode, which drops all mouse-motion events — drag-select works
      # nowhere. 4.8.1 (PR #75) keeps the modes independent. Drop this override
      # once the pinned nixpkgs revision includes 4.8.1.
      package = pkgs.kmscon.override {
        libtsm = pkgs.libtsm.overrideAttrs (old: {
          version = "4.8.1";
          src = pkgs.fetchFromGitHub {
            owner = "kmscon";
            repo = "libtsm";
            tag = "v4.8.1";
            hash = "sha256-hNs+GRIU2wOdzszsSycvLXba3zGqGcEPYovsFAkeWOw=";
          };
        });
      };
      # Take the console keymap from services.xserver.xkb.
      useXkbConfig = true;
      # Console font (family name as known to fontconfig).
      config.font-name = "Hack Nerd Font Mono";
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
