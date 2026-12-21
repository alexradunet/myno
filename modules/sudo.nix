# Sudo: members of the wheel group run sudo without a password.
{ ... }:
{
  nixos.modules.common = {
    security.sudo.wheelNeedsPassword = false;
  };
}
