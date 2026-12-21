# Nix itself: unfree packages and experimental features.
{ ... }:
{
  nixos.modules.common = {
    nixpkgs.config.allowUnfree = true;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
  };
}
