# GNOME desktop for zmeu (the laptop): GDM display manager + GNOME on Wayland.
# Balaur stays headless — this module contributes only to nixos.modules.zmeu.
#
# Radeon iGPU needs the userspace Mesa/RADV drivers (hardware.graphics.enable),
# the same thing modules/graphics.nix provides for balaur's 890M, without the
# 890M-specific tuning comments.
{ ... }:
{
  nixos.modules.zmeu = { ... }: {
    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;

    hardware.graphics.enable = true;

    # Xwayland so X11-only apps still run inside the Wayland session
    # (GNOME 50 itself is Wayland-only; services.xserver.enable stays off).
    programs.xwayland.enable = true;

    # Audio: GNOME's sound settings expect pipewire.
    services.pipewire.enable = true;
  };
}
