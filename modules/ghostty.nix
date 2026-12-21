# Ghostty terminal emulator for zmeu, replacing gnome-console.
# Config lives in ~/.config/ghostty/config (per-user, not declarative yet).
#
# xdg-terminal-exec + /etc/xdg/xdg-terminals.list below: GLib launches desktop
# entries with Terminal=true (e.g. Helix.desktop) by searching PATH for a
# hardcoded list of terminal programs — xdg-terminal-exec, kgx, gnome-terminal,
# mate-terminal, xfce4-terminal, tilix, konsole, nxterm, color-xterm, rxvt,
# dtterm, xterm (gio/gdesktopappinfo.c, prepend_terminal_to_vector, glib 2.90).
# Ghostty is not in that list and, with GNOME core apps stripped, none of them
# was installed, so opening Helix from the app grid failed with "Unable to find
# terminal required for application". xdg-terminal-exec is first in GLib's list
# and resolves the real terminal from xdg-terminals.list, which names ghostty's
# desktop entry (it declares X-TerminalArgExec=-e, so the command is passed
# correctly). The old org.gnome.desktop.default-applications.terminal GSettings
# key is deprecated and ignored by GLib — setting it would do nothing.
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: {
    users.users.alex.packages = [
      pkgs.ghostty
      pkgs.xdg-terminal-exec
    ];

    # Default terminal for Terminal=true desktop entries (proposed XDG Default
    # Terminal Execution spec). /etc/xdg leads XDG_CONFIG_DIRS in the GNOME
    # session; a ~/.config/xdg-terminals.list would override this per user if
    # one is ever created.
    environment.etc."xdg/xdg-terminals.list".text = ''
      com.mitchellh.ghostty.desktop
    '';
  };
}
