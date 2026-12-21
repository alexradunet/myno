# Remote access from the phone: mosh over the router's WireGuard.
# The phone connects with the official WireGuard app (a peer config from the
# router) and reaches this box over SSH/mosh the same way it does from the
# LAN. tmux keeps the barec session alive across disconnects; `brc` starts
# or reattaches it (see interactiveShellInit below).
#
# Deliberately NOT here yet:
#   - Keys-only SSH. ~/.ssh/authorized_keys does not exist yet, so flipping
#     PasswordAuthentication off in ssh.nix would lock Alex out. Once the
#     phone/laptop public keys are in place, flip it there — and note that
#     ssh.nix's "only reachable on the local network" comment stops being
#     true the moment the phone roams over WireGuard.
#   - Tailscale. The router's WireGuard already covers roaming; Tailscale
#     (or self-hosted Headscale) is the fallback if that path ever goes away.
{ ... }:
{
  nixos.modules.balaur = { ... }: {
    programs.mosh.enable = true;

    # mosh's server side listens on UDP 60000-61000. The router must route
    # or forward this range to the box for mosh to work over WireGuard;
    # plain SSH over the tunnel needs nothing new here.
    networking.firewall.allowedUDPPortRanges = [
      { from = 60000; to = 61000; }
    ];

    # Wrap barec in a persistent tmux session so the agent survives SSH
    # disconnects: `brc` starts or reattaches session `barec`; the session
    # keeps running when the phone walks off the network. Defined only
    # outside tmux, so tty1 (which auto-attaches to `main`) does not nest.
    programs.bash.interactiveShellInit = ''
      if [ -z "''${TMUX-}" ]; then
        alias brc='tmux new-session -A -s barec barec'
      fi
    '';
  };
}
