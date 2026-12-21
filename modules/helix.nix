# Helix editor (`hx`), installed for alex.
# Exports EDITOR=hx VISUAL=hx so git, gh, sudoedit etc. open Helix;
# here that is environment.sessionVariables, system-wide.
# A per-user helix/config.toml (catppuccin_mocha theme, tmux clipboard
# provider, bar cursor, indent guides) is deliberately NOT set up yet:
# it needs home-manager or a manual symlink, which was left out of scope.
# Until then hx runs with defaults.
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
