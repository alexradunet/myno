# Alex's shared workspace. Memory and global instructions are real directories,
# not symlinks: programs.barec (modules/barec.nix) points Barec at them, and
# modules/barec-sync.nix synchronizes each as its own Syncthing folder.
{ ... }:
{
  nixos.modules.common = {
    systemd.tmpfiles.rules = [
      "d /mynos 0755 alex users - -"
      "d /mynos/repos 0755 alex users - -"
      "d /mynos/wiki 0755 alex users - -"
      "d /mynos/memory 0755 alex users - -"
      "d /mynos/agents 0755 alex users - -"
    ];
  };
}
