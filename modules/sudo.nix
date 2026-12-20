# Sudo: members of the wheel group run sudo without a password.
{ ... }:
{
  nixos.modules.host = {
    security.sudo.wheelNeedsPassword = false;
  };
}
