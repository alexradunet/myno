# Networking.
{ ... }:
{
  nixos.modules.common = {
    networking.networkmanager.enable = true;
  };
}
