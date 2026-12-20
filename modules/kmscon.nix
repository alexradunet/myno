# Console emulator: kmscon (userspace VT via KMS) instead of the in-kernel VT.
{ ... }:
{
  nixos.modules.host = { pkgs, ... }: {
    services.kmscon = {
      enable = true;
      # Take the console keymap from services.xserver.xkb.
      useXkbConfig = true;
      # Console font (family name as known to fontconfig).
      config.font-name = "Hack Nerd Font Mono";
    };

    # Hack Nerd Font Mono: terminal font with Romanian diacritics,
    # box/block drawing, braille and Nerd Font icons.
    fonts.packages = [ pkgs.nerd-fonts.hack ];
  };
}
