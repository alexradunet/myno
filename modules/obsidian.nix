# Obsidian for zmeu: edit the shared /mynos/wiki second brain on the laptop.
# The vault is synchronized by Syncthing; Obsidian itself is not installed on balaur.
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: let
    openWiki = pkgs.writeShellApplication {
      name = "open-wiki";
      runtimeInputs = [ pkgs.obsidian ];
      text = ''
        set -eu
        vault=/mynos/wiki
        if [ ! -d "$vault" ]; then
          printf '%s\n' "Wiki vault not found: $vault" >&2
          exit 1
        fi
        # The first open registers the existing folder through Obsidian itself.
        # Later opens use its registered vault name, "wiki", and open the dashboard.
        if [ ! -f "$HOME/.config/obsidian/obsidian.json" ] ||
            ! grep -Fq "\"path\":\"$vault\"" "$HOME/.config/obsidian/obsidian.json"; then
          obsidian-cli "$vault"
        else
          obsidian 'obsidian://open?vault=wiki&file=Home.md'
        fi
      '';
    };
  in {
    users.users.alex.packages = [ pkgs.obsidian openWiki ];
  };
}
