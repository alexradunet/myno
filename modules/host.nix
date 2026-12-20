# This machine's identity.
{ ... }:
{
  nixos.modules.host = {
    networking.hostName = "nixos";
    system.stateVersion = "26.11";
  };
}
