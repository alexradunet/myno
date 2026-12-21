# zmeu's identity: the laptop (AMD CPU + Radeon iGPU, GNOME desktop).
# Hardware scan lives in ./zmeu-hardware.nix, desktop in ./gnome.nix.
{ ... }:
{
  nixos.modules.zmeu = {
    networking.hostName = "zmeu";
    system.stateVersion = "26.11";
  };
}
