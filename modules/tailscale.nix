# Tailscale mesh VPN for machine-to-machine connectivity.
# Both balaur and zmeu join the same tailnet — each gets a stable
# 100.x.y.z address and a MagicDNS name (e.g. balaur.tailnet.ts.net).
# Works on LAN and away, no router configuration needed.
#
# After deploying, authenticate each machine once:
#   sudo tailscale up
# This prints a login URL — open it, approve, and the machine joins
# the tailnet. Subsequent boots connect automatically.
#
# openFirewall opens UDP 41641 for direct WireGuard connections between
# peers. Without it Tailscale falls back to DERP relays (slower).
{ ... }:
{
  nixos.modules.common = { ... }: {
    services.tailscale.enable = true;
    services.tailscale.openFirewall = true;
  };
}
