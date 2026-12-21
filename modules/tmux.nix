# Terminal multiplexer.
# Config ported from balaur-os (Fedora): ./tmux.conf next to this file,
# installed system-wide as /etc/tmux.conf. See that file's header for what
# was deliberately not ported (barec/chawan/tmux-sixel helper scripts).
# Settings with dedicated NixOS options live here, not in tmux.conf:
# terminal, baseIndex, historyLimit, escapeTime, clock24 (tmux's built-in
# default is 24h, which balaur-os kept; the NixOS module default is 12h).
{ ... }:
{
  nixos.modules.common = { pkgs, ... }: {
    programs.tmux = {
      enable = true;
      # tmux 3.8a, the bugfix release over the 3.8 our pinned nixpkgs
      # (2026-06) ships; upstream's master is 3.9-dev, not released.
      # Upstream tags carry no "v" prefix. Drop this override once the
      # pinned nixpkgs revision includes 3.8a.
      package = pkgs.tmux.overrideAttrs (old: {
        version = "3.8a";
        src = pkgs.fetchFromGitHub {
          owner = "tmux";
          repo = "tmux";
          tag = "3.8a";
          hash = "sha256-mRgO/v2xjkkzmH5PjkQXJ3yjW4JzDM7ocHID/O/1cM8=";
        };
      });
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
