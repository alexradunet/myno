# Kitty terminal emulator for zmeu, replacing Ghostty.
# System defaults live in /etc/xdg/kitty/kitty.conf (./kitty.conf); a per-user
# ~/.config/kitty/kitty.conf overrides them.
#
# xdg-terminal-exec + /etc/xdg/xdg-terminals.list below: GLib launches desktop
# entries with Terminal=true (e.g. Helix.desktop) by searching PATH for a
# hardcoded list of terminal programs — xdg-terminal-exec, kgx, gnome-terminal,
# mate-terminal, xfce4-terminal, tilix, konsole, nxterm, color-xterm, rxvt,
# dtterm, xterm (gio/gdesktopappinfo.c, prepend_terminal_to_vector, glib 2.90).
# Kitty is not in that list and, with GNOME core apps stripped, none of them
# was installed, so opening Helix from the app grid failed with "Unable to find
# terminal required for application". xdg-terminal-exec is first in GLib's list
# and resolves the real terminal from xdg-terminals.list, which names kitty's
# desktop entry (it declares X-TerminalArgExec=--, so the command is passed
# correctly). The old org.gnome.desktop.default-applications.terminal GSettings
# key is deprecated and ignored by GLib — setting it would do nothing.
{ ... }:
{
  nixos.modules.common = { pkgs, ... }: {
    # tmux negotiates capabilities with the outer terminal on the machine where
    # the tmux server runs. Install only kitty's terminfo on both hosts so
    # zmeu -> SSH -> tmux on balaur works without a graphical package on balaur.
    # For other SSH hosts, run `kitten ssh user@host` from a fresh kitty window
    # before entering tmux; it copies terminfo and sets up shell integration.
    # Upstream warns that this bootstrap may not work inside a multiplexer.
    environment.systemPackages = [ pkgs.kitty.terminfo ];
  };

  nixos.modules.zmeu = { pkgs, ... }: {
    users.users.alex.packages = [
      pkgs.kitty
      pkgs.xdg-terminal-exec
    ];

    # Match balaur's console font and supply tmux's Powerline/Nerd Font glyphs.
    fonts.packages = [ pkgs.nerd-fonts.hack ];

    environment.etc."xdg/kitty/kitty.conf".text = builtins.readFile ./kitty.conf;

    # Default terminal for Terminal=true desktop entries (proposed XDG Default
    # Terminal Execution spec). /etc/xdg leads XDG_CONFIG_DIRS in the GNOME
    # session; a ~/.config/xdg-terminals.list would override this per user if
    # one is ever created.
    environment.etc."xdg/xdg-terminals.list".text = ''
      kitty.desktop
    '';
  };
}
