# OpenSSH server. Password login stays enabled on purpose: this machine
# is only reachable on the local network or through the router's
# WireGuard, so key-only auth is not required.
{ ... }:
{
  nixos.modules.common = {
    services.openssh = {
      enable = true;
      settings.PasswordAuthentication = true;
    };
    # services.openssh.openFirewall defaults to true, so TCP/22 is open.
  };
}
