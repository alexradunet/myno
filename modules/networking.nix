# Networking.
{ ... }:
{
  nixos.modules.host = {
    networking.networkmanager.enable = true;
  };
}
