# GNOME desktop for zmeu (the laptop): GDM display manager + GNOME on Wayland.
# Balaur stays headless — this module contributes only to nixos.modules.zmeu.
#
# Radeon iGPU needs the userspace Mesa/RADV drivers (hardware.graphics.enable),
# the same thing modules/graphics.nix provides for balaur's 890M, without the
# 890M-specific tuning comments.
#
# Core apps are stripped (services.gnome.core-apps.enable = false) so the
# default GNOME app suite (epiphany, gnome-console, gnome-text-editor, loupe,
# showtime, papers, calculator, maps, weather, ...) is not installed.
# Nautilus is added back explicitly — it is the one core app we keep.
# Replacement apps live in their own modules: ghostty.nix, chromium.nix,
# protonvpn.nix.
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: {
    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;

    # Strip the default GNOME app suite; add back only what we want.
    services.gnome.core-apps.enable = false;

    hardware.graphics.enable = true;

    # Xwayland so X11-only apps still run inside the Wayland session
    # (GNOME 50 itself is Wayland-only; services.xserver.enable stays off).
    programs.xwayland.enable = true;

    # Audio: GNOME's sound settings expect pipewire.
    services.pipewire.enable = true;

    # File manager — the one GNOME core app we keep.
    users.users.alex.packages = [ pkgs.nautilus ];
  };
}
