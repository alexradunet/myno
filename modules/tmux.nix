# Terminal multiplexer.
# Config ported from balaur-os (Fedora): ./tmux.conf next to this file,
# installed system-wide as /etc/tmux.conf. See that file's header for what
# was deliberately not ported (barec/chawan/tmux-sixel helper scripts).
# Settings with dedicated NixOS options live here, not in tmux.conf:
# terminal, baseIndex, historyLimit, escapeTime, clock24 (tmux's built-in
# default is 24h, which balaur-os kept; the NixOS module default is 12h).
{ ... }:
{
  nixos.modules.host = {
    programs.tmux = {
      enable = true;
      terminal = "tmux-256color";
      baseIndex = 1;
      historyLimit = 50000;
      escapeTime = 10;
      clock24 = true;
      extraConfig = builtins.readFile ./tmux.conf;
    };
  };
}
