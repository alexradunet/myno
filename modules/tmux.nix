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

    # Auto-attach tmux on tty1 login, ported from balaur-os's bash/vt.sh:
    #   tty1  tmux session `main`, the main interface; detaching or closing
    #         it logs out (the `&& exit`)
    #   tty2+ a plain shell (nothing here)
    # Guards keep SSH sessions and nested shells unaffected: interactive
    # login shell only, not already inside tmux, and only on VT 1.
    # On failure (no tmux server etc.) it stays in a shell to fix it.
    programs.bash.interactiveShellInit = ''
      if [ -z "''${TMUX-}" ] && [[ $- == *i* ]] && shopt -q login_shell; then
        case "''${XDG_VTNR-}" in
          1) tmux new-session -A -s main && exit ;;
        esac
      fi
    '';
  };
}
