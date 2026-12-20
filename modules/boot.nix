# Boot loader.
{ ... }:
{
  nixos.modules.host = {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
  };
}
