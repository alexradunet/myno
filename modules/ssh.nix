# OpenSSH server. Key-only auth — PasswordAuthentication is disabled.
# All devices (balaur, zmeu, phone) authenticate via ed25519 keys
# managed in modules/ssh-keys.nix.
#
# Both hosts are reachable via Tailscale (modules/tailscale.nix) and
# on the LAN. Password auth was previously enabled as a bootstrap
# measure; it is now disabled now that key-based auth is confirmed
# working on all devices.
{ ... }:
{
  nixos.modules.common = {
    services.openssh = {
      enable = true;
      settings.PasswordAuthentication = false;
    };
    # services.openssh.openFirewall defaults to true, so TCP/22 is open.
  };
}
