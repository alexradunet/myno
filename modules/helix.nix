# Helix editor (`hx`), installed for alex.
# Ported from balaur-os, which also exports EDITOR=hx VISUAL=hx (its
# bash/editor.sh) so git, gh, sudoedit etc. open Helix; here that is
# environment.sessionVariables, system-wide.
# balaur-os's helix/config.toml (catppuccin_mocha theme, tmux clipboard
# provider, bar cursor, indent guides) is deliberately NOT ported yet:
# per-user ~/.config/helix/config.toml needs home-manager or a manual
# symlink, which was left out of scope. Until then hx runs with defaults.
{ ... }:
{
  nixos.modules.common = { pkgs, ... }: {
    users.users.alex.packages = [ pkgs.helix ];
    environment.sessionVariables = {
      EDITOR = "hx";
      VISUAL = "hx";
    };
  };
}
