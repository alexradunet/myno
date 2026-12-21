# Boot loader.
{ ... }:
{
  nixos.modules.common = {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
  };
}
