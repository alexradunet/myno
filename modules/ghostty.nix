# Ghostty terminal emulator for zmeu, replacing gnome-console.
# Config lives in ~/.config/ghostty/config (per-user, not declarative yet).
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: {
    users.users.alex.packages = [ pkgs.ghostty ];
  };
}
